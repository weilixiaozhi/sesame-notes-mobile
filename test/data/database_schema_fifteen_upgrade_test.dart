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

/// 只声明结构 14 的旧客户端，迁移回调按旧版本策略拒绝更新结构的数据库。
class _SchemaFourteenClientDatabase extends SesameDatabase {
  _SchemaFourteenClientDatabase(super.executor) : super.withExecutor();

  @override
  int get schemaVersion => 14;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async => throw StateError('旧客户端不允许建库'),
    onUpgrade: (_, _, _) async => throw StateError('旧客户端不支持更新结构的数据库'),
    beforeOpen: (_) async {},
  );
}

/// 通过真实文件、后台连接和失败回滚验证结构 15 的增量边界。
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

  test('结构14升级到15只补分摊UUID列与索引，业务行和既有结构保持原值', () async {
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
      logger.error('SchemaFifteenTest', '结构14升级到15验证失败', error, stack);
      rethrow;
    } finally {
      await db.close();
      raw.close();
    }
  });

  test('结构13经结构14链路升级到15，图片表与UUID列同时补齐且业务行保留', () async {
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
      expect(raw.select('PRAGMA quick_check').single.values.single, 'ok');
    } catch (error, stack) {
      logger.error('SchemaFifteenTest', '结构13升级到15验证失败', error, stack);
      rethrow;
    } finally {
      await db.close();
      raw.close();
    }
  });

  test('结构15索引已占用时增量迁移整体回滚，版本与结构均保持来源状态', () async {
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

  test('结构15缺少UUID列时按当前版本拒绝打开，不自动补结构', () async {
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

  test('旧14客户端打开15库安全拒绝，版本、结构与数据均不改写', () async {
    final file = File(p.join(directory.path, 'old-client.sqlite'));
    await createSchemaUpgradeDatabaseFixture(file, 14);
    final upgraded = SesameDatabase.withExecutor(NativeDatabase(file));
    try {
      await upgraded.customSelect('SELECT 1').get();
    } finally {
      await upgraded.close();
    }
    final raw = sql.sqlite3.open(file.path);
    final oldClient = _SchemaFourteenClientDatabase(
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
