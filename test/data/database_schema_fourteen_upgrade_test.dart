import 'dart:convert';
import 'dart:io';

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

/// 记录保留表的索引、触发器和外键关系，不把物理根页位置当作业务身份。
String _preservedObjects(sql.Database raw) => jsonEncode({
  'objects': [
    for (final row in raw.select(
      "SELECT type,name,tbl_name,sql FROM sqlite_master WHERE type IN ('index','trigger') "
      "AND tbl_name NOT IN ('cloud_record_edit_histories','memo_media') "
      // 结构 15 的增量索引不属于来源对象，单独由结构 15 用例核验。
      "AND name <> 'idx_transaction_splits_split' ORDER BY type,name",
    ))
      Map<String, Object?>.from(row),
  ],
  'foreign_keys': {
    for (final row in raw.select(
      "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' "
      "AND name NOT IN ('recovery_logs','cloud_record_edit_histories','memo_media') ORDER BY name",
    ))
      row['name'] as String: [
        for (final foreignKey in raw.select(
          'PRAGMA foreign_key_list("${row['name']}")',
        ))
          Map<String, Object?>.from(foreignKey),
      ],
  },
});

/// 通过真实文件、后台连接、WAL 和失败回滚验证结构变更的数据边界。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  setUp(() async {
    resetGlobalTestState();
    directory = await createTestTempDirectory('schema-fourteen-upgrade-');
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
      logger.error('SchemaFourteenTest', '清理测试独占目录失败', error, stack);
      rethrow;
    }
  });

  for (final version in [10, 11, 12, 13]) {
    test('结构$version升级到16，所有非目标数据和结构对象原样保留', () async {
      final file = File(p.join(directory.path, 'source.sqlite'));
      await createSchemaUpgradeDatabaseFixture(file, version);
      final raw = sql.sqlite3.open(file.path);
      final db = _database(raw);
      try {
        final before = databaseRows(raw);
        final objects = _preservedObjects(raw);
        if (version == 10) {
          expect(
            before['ledgers']!.every((row) => row['origin_last_revision'] == 7),
            isTrue,
          );
          expect(
            before['sync_state']!.every(
              (row) =>
                  row['last_push_at'] != null && row['last_pull_at'] != null,
            ),
            isTrue,
          );
          expect(
            before['sync_pull_errors']!.single['user_action'],
            'retry_requested',
          );
          expect(before['sync_pull_errors']!.single['error_message'], '保留拉取错误');
          expect(before['recovery_logs'], isNotEmpty);
        }
        final errorBefore = before['sync_pull_errors']!.single;
        if (version < 12) {
          // 版本 12 已移除成员来源缓存和拉取错误的展示字段。
          expect(
            before['ledger_members']!.every(
              (row) => row['origin_account_id'] != null,
            ),
            isTrue,
          );
          expect(errorBefore['attempt_count'], 4);
          expect(
            errorBefore['first_seen_at'],
            lessThan(errorBefore['last_attempt_at'] as int),
          );
        }

        await db.customSelect('SELECT 1').get();

        expect(raw.userVersion, currentSchemaVersion);
        expect(databaseRows(raw), expectedUpgradedRows(before));
        expect(_preservedObjects(raw), objects);
        final failure = await db.select(db.syncPullErrors).getSingle();
        expect(failure.rawChangeJson, errorBefore['raw_change_json']);
        expect(failure.errorClass, 'FormatException');
        expect(failure.stackTrace, errorBefore['stack_trace']);
        expect(
          failure.resolvedAt!.millisecondsSinceEpoch ~/ 1000,
          errorBefore['resolved_at'],
        );
        expect(raw.select('PRAGMA foreign_keys').single.values.single, 1);
        expect(raw.select('PRAGMA foreign_key_check'), isEmpty);
        expect(raw.select('PRAGMA quick_check').single.values.single, 'ok');
        expect(
          (await db.select(db.transactions).getSingle()).amount,
          schemaTenAmount,
        );
        expect((await db.select(db.dayEvents).getSingle()).name, '保留生日');
        expect((await db.select(db.memoEntries).getSingle()).title, '保留标题');
        expect(
          (await db.select(db.fitnessEntities).getSingle()).payload,
          contains('保留训练'),
        );
        expect(
          (await db.select(db.syncChanges).get())
              .singleWhere((row) => row.entityId == 'transaction')
              .frozenRequest,
          schemaTenFrozen,
        );
      } catch (error, stack) {
        logger.error('SchemaFourteenTest', '完整结构清理数据保留验证失败', error, stack);
        rethrow;
      } finally {
        await db.close();
        raw.close();
      }
    });
  }

  test('后台连接读取已提交未落盘WAL，升级后重复打开不改写业务或四域水位', () async {
    final file = File(p.join(directory.path, 'wal.sqlite'));
    await createSchemaUpgradeDatabaseFixture(file, 11);
    final raw = sql.sqlite3.open(file.path);
    try {
      expect(raw.select('PRAGMA journal_mode=WAL').single.values.single, 'wal');
      raw.execute('PRAGMA wal_autocheckpoint=0');
      final mainBytes = await file.readAsBytes();
      raw.execute("UPDATE transactions SET amount='9876543210.123456789'");
      raw.execute(
        'UPDATE sync_changes SET frozen_request=? WHERE entity_id=?',
        ['{ WAL未确认冻结原文\n', 'unknown'],
      );
      expect(await File('${file.path}-wal').length(), greaterThan(0));
      expect(await file.readAsBytes(), mainBytes);
      final before = databaseRows(raw);
      String? committed;
      for (var attempt = 0; attempt < 3; attempt++) {
        final db = SesameDatabase.withExecutor(
          NativeDatabase.createInBackground(file),
        );
        try {
          await db.customSelect('SELECT 1').get();
          expect(databaseRows(raw), expectedUpgradedRows(before));
          final snapshot = databaseSnapshot(raw);
          if (committed != null) expect(snapshot, committed);
          committed = snapshot;
        } finally {
          await db.close();
        }
      }
    } catch (error, stack) {
      logger.error('SchemaFourteenTest', 'WAL与重复启动保留验证失败', error, stack);
      rethrow;
    } finally {
      raw.close();
    }
  });

  test('结构12升级新增的缓存表与新建库结构完全一致', () async {
    final file = File(p.join(directory.path, 'cache-schema.sqlite'));
    await createSchemaUpgradeDatabaseFixture(file, 12);
    final raw = sql.sqlite3.open(file.path);
    final db = _database(raw);
    final freshRaw = sql.sqlite3.openInMemory();
    final freshDb = _database(freshRaw);
    try {
      await db.customSelect('SELECT 1').get();
      await freshDb.customSelect('SELECT 1').get();
      for (final type in ['table', 'index']) {
        final migrated = raw
            .select(
              "SELECT name,sql FROM sqlite_master WHERE type=? AND tbl_name='cloud_record_edit_histories' ORDER BY name",
              [type],
            )
            .map((row) => Map<String, Object?>.from(row))
            .toList();
        final created = freshRaw
            .select(
              "SELECT name,sql FROM sqlite_master WHERE type=? AND tbl_name='cloud_record_edit_histories' ORDER BY name",
              [type],
            )
            .map((row) => Map<String, Object?>.from(row))
            .toList();
        expect(migrated, created, reason: '迁移与新建的$type定义必须一致');
      }
    } catch (error, stack) {
      logger.error('SchemaFourteenTest', '缓存表结构一致性验证失败', error, stack);
      rethrow;
    } finally {
      await db.close();
      raw.close();
      await freshDb.close();
      freshRaw.close();
    }
  });

  test('结构13升级新增的图片表与新建库结构完全一致', () async {
    final file = File(p.join(directory.path, 'media-schema.sqlite'));
    await createSchemaUpgradeDatabaseFixture(file, 13);
    final raw = sql.sqlite3.open(file.path);
    final db = _database(raw);
    final freshRaw = sql.sqlite3.openInMemory();
    final freshDb = _database(freshRaw);
    try {
      await db.customSelect('SELECT 1').get();
      await freshDb.customSelect('SELECT 1').get();
      for (final type in ['table', 'index', 'trigger']) {
        final migrated = raw
            .select(
              "SELECT name,sql FROM sqlite_master WHERE type=? AND tbl_name='memo_media' ORDER BY name",
              [type],
            )
            .map((row) => Map<String, Object?>.from(row))
            .toList();
        final created = freshRaw
            .select(
              "SELECT name,sql FROM sqlite_master WHERE type=? AND tbl_name='memo_media' ORDER BY name",
              [type],
            )
            .map((row) => Map<String, Object?>.from(row))
            .toList();
        expect(migrated, created, reason: '迁移与新建的$type定义必须一致');
      }
      expect((await db.select(db.memoMedia).get()), isEmpty);
    } catch (error, stack) {
      logger.error('SchemaFourteenTest', '图片表结构一致性验证失败', error, stack);
      rethrow;
    } finally {
      await db.close();
      raw.close();
      await freshDb.close();
      freshRaw.close();
    }
  });

  for (final version in [10, 11]) {
    test('结构$version最后删列被额外索引阻止时，所有前置删列完整回滚', () async {
      final file = File(p.join(directory.path, 'rollback.sqlite'));
      await createSchemaUpgradeDatabaseFixture(file, version);
      final raw = sql.sqlite3.open(file.path);
      final db = _database(raw);
      try {
        raw.execute(
          'CREATE INDEX keep_attempt_count ON sync_pull_errors(attempt_count)',
        );
        final before = databaseSnapshot(raw);
        await expectLater(
          db.customSelect('SELECT 1').get(),
          throwsA(
            predicate<Object>(
              (error) => error.toString().contains('keep_attempt_count'),
            ),
          ),
        );
        expect(databaseSnapshot(raw), before);
      } catch (error, stack) {
        logger.error('SchemaFourteenTest', '中途删列失败回滚验证失败', error, stack);
        rethrow;
      } finally {
        await db.close();
        raw.close();
      }
    });
  }

  for (final (name, statement) in <(String, String)>[
    ('缺少预期列', 'ALTER TABLE ledgers DROP COLUMN origin_last_revision'),
    ('业务额外列', 'ALTER TABLE ledgers ADD COLUMN unknown_value TEXT'),
    ('未知表', 'CREATE TABLE external_records(id TEXT PRIMARY KEY)'),
    ('缺少待删表', 'DROP TABLE recovery_logs'),
    ('待删表未知列', 'ALTER TABLE recovery_logs ADD COLUMN unknown_value TEXT'),
    ('依赖待删表的视图', 'CREATE VIEW recovery_view AS SELECT * FROM recovery_logs'),
    ('外键悬空', "UPDATE transaction_splits SET transaction_id='missing'"),
    ('来源版本6', 'PRAGMA user_version=6'),
    ('来源版本9', 'PRAGMA user_version=9'),
    ('来源结构不匹配14', 'PRAGMA user_version=14'),
    ('来源结构不匹配15', 'PRAGMA user_version=15'),
    ('未来版本', 'PRAGMA user_version=${currentSchemaVersion + 1}'),
  ]) {
    test('$name拒绝打开并完整保留原结构和数据', () async {
      final file = File(p.join(directory.path, 'invalid.sqlite'));
      await createSchemaUpgradeDatabaseFixture(file, 10);
      final raw = sql.sqlite3.open(file.path);
      final db = _database(raw);
      try {
        raw.execute(statement);
        final before = databaseSnapshot(raw);
        await expectLater(
          db.customSelect('SELECT 1').get(),
          throwsA(isA<StateError>()),
        );
        expect(databaseSnapshot(raw), before);
      } catch (error, stack) {
        logger.error('SchemaFourteenTest', '无损拒绝验证失败：$name', error, stack);
        rethrow;
      } finally {
        await db.close();
        raw.close();
      }
    });
  }
}
