import 'dart:io';

import 'package:drift/drift.dart' show MigrationStrategy;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sesame_notes/core/logging/logger_service.dart';
import 'package:sesame_notes/data/db.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import '../helpers/schema_upgrade_database_fixture.dart';
import '../helpers/test_isolation.dart';

/// 持有底层连接，以完整检查提交结果和失败后的原始数据库。
SesameDatabase _database(sql.Database raw) => SesameDatabase.withExecutor(
  NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
);

/// 只声明结构 15 的旧客户端，迁移回调按旧版本策略拒绝更新结构的数据库。
class _SchemaFifteenClientDatabase extends SesameDatabase {
  _SchemaFifteenClientDatabase(super.executor) : super.withExecutor();

  @override
  int get schemaVersion => 15;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async => throw StateError('旧客户端不允许建库'),
    onUpgrade: (_, _, _) async => throw StateError('旧客户端不支持更新结构的数据库'),
    beforeOpen: (_) async {},
  );
}

/// 通过真实文件、后台连接和失败回滚验证结构 15、16 的增量边界。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  setUp(() async {
    resetGlobalTestState();
    directory = await createTestTempDirectory('schema-fifteen-upgrade-');
  });
  tearDown(() async {
    try {
      if (!p.isWithin(
        p.normalize(Directory('Temp').absolute.path),
        p.normalize(directory.absolute.path),
      )) {
        throw StateError('测试目录不在项目 Temp 内');
      }
      await directory.delete(recursive: true);
    } catch (error, stack) {
      logger.error('SchemaFifteenTest', '清理测试独占目录失败', error, stack);
      rethrow;
    }
  });

  test('结构14升级到16补齐分摊UUID列并按新约束重建备忘录表', () async {
    final file = File(p.join(directory.path, 'from14.sqlite'));
    await createSchemaUpgradeDatabaseFixture(file, 14);
    final raw = sql.sqlite3.open(file.path);
    final db = _database(raw);
    try {
      final before = databaseRows(raw);
      await db.customSelect('SELECT 1').get();

      expect(raw.userVersion, currentSchemaVersion);
      expect(databaseRows(raw), expectedUpgradedRows(before));

      final column = raw
          .select('PRAGMA table_info(transaction_splits)')
          .singleWhere((row) => row['name'] == 'split_id');
      expect(
        (column['type'], column['notnull'], column['dflt_value'], column['pk']),
        ('TEXT', 0, null, 0),
        reason: '服务端分摊 UUID 允许本地未同步行为空',
      );
      expect(
        raw
            .select(
              "SELECT sql FROM sqlite_master WHERE type='index' AND name='idx_transaction_splits_split'",
            )
            .single['sql'],
        transactionSplitsSplitIndexSql,
      );
      expect(
        raw
            .select("PRAGMA index_info('idx_transaction_splits_split')")
            .map((row) => row['name'])
            .toList(),
        ['transaction_id', 'split_id'],
      );
      expect(
        raw
            .select(
              "SELECT sql FROM sqlite_master WHERE name='idx_transaction_splits_member'",
            )
            .single['sql'],
        contains('UNIQUE INDEX'),
        reason: '既有分摊唯一键不变',
      );
      final memoTable =
          raw
                  .select(
                    "SELECT sql FROM sqlite_master WHERE type='table' AND name='memo_entries'",
                  )
                  .single['sql']
              as String;
      expect(
        memoTable,
        contains(memoEntryNormalOrderCheck),
        reason: '普通笔记分支允许非负顺序键，空键继续兼容旧数据',
      );
      expect(memoTable, isNot(contains(legacyMemoEntryNormalOrderCheck)));

      final split = await db.select(db.transactionSplits).getSingle();
      expect(
        (split.transactionId, split.memberId, split.amount, split.splitId),
        ('transaction', 'deleted-member', '12.3400', null),
      );
      expect(raw.select('PRAGMA foreign_key_check'), isEmpty);
      expect(raw.select('PRAGMA quick_check').single.values.single, 'ok');
      expect(
        raw.select('PRAGMA foreign_keys').single.values.single,
        1,
        reason: '打开连接后外键约束生效',
      );
    } catch (error, stack) {
      logger.error('SchemaFifteenTest', '结构14升级到16验证失败', error, stack);
      rethrow;
    } finally {
      await db.close();
      raw.close();
    }
  });

  test('结构13经结构14链路升级到16，图片表、UUID列与备忘录重建同时生效', () async {
    final file = File(p.join(directory.path, 'from13.sqlite'));
    await createSchemaUpgradeDatabaseFixture(file, 13);
    final raw = sql.sqlite3.open(file.path);
    final db = _database(raw);
    try {
      final before = databaseRows(raw);
      await db.customSelect('SELECT 1').get();

      expect(raw.userVersion, currentSchemaVersion);
      expect(databaseRows(raw), expectedUpgradedRows(before));
      final tables = raw
          .select("SELECT name FROM sqlite_master WHERE type='table'")
          .map((row) => row['name'])
          .toSet();
      expect(
        tables,
        containsAll([
          'cloud_record_edit_histories',
          'memo_media',
          'transaction_splits',
        ]),
      );
      expect(
        raw
            .select('PRAGMA table_info(transaction_splits)')
            .map((row) => row['name']),
        contains('split_id'),
      );
      expect(
        raw
            .select("PRAGMA index_list('transaction_splits')")
            .map((row) => row['name']),
        contains('idx_transaction_splits_split'),
      );
      expect(await db.select(db.memoMedia).get(), isEmpty);
      expect(
        (await db.select(db.transactionSplits).getSingle()).splitId,
        isNull,
      );
      expect(
        raw
            .select(
              "SELECT name FROM sqlite_master WHERE type='trigger' AND tbl_name='memo_entries'",
            )
            .map((row) => row['name']),
        contains('memo_entry_parent_immutable'),
      );
      expect(raw.select('PRAGMA quick_check').single.values.single, 'ok');
    } catch (error, stack) {
      logger.error('SchemaFifteenTest', '结构13升级到16验证失败', error, stack);
      rethrow;
    } finally {
      await db.close();
      raw.close();
    }
  });

  test('结构15增量索引已占用时整条链整体回滚，版本与结构均保持来源状态', () async {
    final file = File(p.join(directory.path, 'rollback.sqlite'));
    await createSchemaUpgradeDatabaseFixture(file, 14);
    final raw = sql.sqlite3.open(file.path);
    final db = _database(raw);
    try {
      raw.execute(
        'CREATE INDEX idx_transaction_splits_split ON transaction_splits(amount)',
      );
      final before = databaseSnapshot(raw);
      await expectLater(
        db.customSelect('SELECT 1').get(),
        throwsA(
          predicate<Object>(
            (error) =>
                error.toString().contains('idx_transaction_splits_split'),
          ),
        ),
      );
      expect(databaseSnapshot(raw), before);
    } catch (error, stack) {
      logger.error('SchemaFifteenTest', '结构15失败回滚验证失败', error, stack);
      rethrow;
    } finally {
      await db.close();
      raw.close();
    }
  });

  test('结构14标记携带15结构时拒绝打开并完整保留原文件', () async {
    final file = File(p.join(directory.path, 'mislabeled.sqlite'));
    await createSchemaUpgradeDatabaseFixture(file, 14);
    final raw = sql.sqlite3.open(file.path);
    final db = _database(raw);
    try {
      raw.execute('ALTER TABLE transaction_splits ADD COLUMN split_id TEXT');
      final before = databaseSnapshot(raw);
      await expectLater(
        db.customSelect('SELECT 1').get(),
        throwsA(isA<StateError>()),
      );
      expect(databaseSnapshot(raw), before);
    } catch (error, stack) {
      logger.error('SchemaFifteenTest', '来源结构越级拒绝验证失败', error, stack);
      rethrow;
    } finally {
      await db.close();
      raw.close();
    }
  });

  test('结构16版本缺少UUID列时按当前版本拒绝打开，不自动补结构', () async {
    final file = File(p.join(directory.path, 'missing-column.sqlite'));
    await createSchemaUpgradeDatabaseFixture(file, 14);
    final raw = sql.sqlite3.open(file.path);
    final db = _database(raw);
    try {
      raw.execute('PRAGMA user_version=$currentSchemaVersion');
      final before = databaseSnapshot(raw);
      await expectLater(
        db.customSelect('SELECT 1').get(),
        throwsA(isA<StateError>()),
      );
      expect(databaseSnapshot(raw), before);
    } catch (error, stack) {
      logger.error('SchemaFifteenTest', '当前版本缺列拒绝验证失败', error, stack);
      rethrow;
    } finally {
      await db.close();
      raw.close();
    }
  });

  test('旧15客户端打开16库安全拒绝，版本、结构与数据均不改写', () async {
    final file = File(p.join(directory.path, 'old-client.sqlite'));
    await createSchemaUpgradeDatabaseFixture(file, 14);
    final upgraded = SesameDatabase.withExecutor(NativeDatabase(file));
    try {
      await upgraded.customSelect('SELECT 1').get();
    } finally {
      await upgraded.close();
    }
    final raw = sql.sqlite3.open(file.path);
    final oldClient = _SchemaFifteenClientDatabase(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    try {
      final before = databaseSnapshot(raw);
      await expectLater(
        oldClient.customSelect('SELECT 1').get(),
        throwsA(isA<StateError>()),
      );
      expect(databaseSnapshot(raw), before);
      expect(raw.userVersion, currentSchemaVersion);
    } catch (error, stack) {
      logger.error('SchemaFifteenTest', '旧客户端拒绝打开验证失败', error, stack);
      rethrow;
    } finally {
      await oldClient.close();
      raw.close();
    }
  });
}
