import 'dart:io';

import 'package:drift/drift.dart' show MigrationStrategy;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sesame_notes/core/logging/logger_service.dart';
import 'package:sesame_notes/data/db.dart';
import 'package:sesame_notes/data/repositories/local/memo_repository.dart';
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

/// 在结构 15 的夹具里补普通笔记和账号卡片，覆盖回填、墓碑与跨本独立分配。
void _seedMemoRows(sql.Database raw) {
  for (final (id, name, type) in [
    ('normal-a', '普通本甲', 'normal'),
    ('normal-b', '普通本乙', 'normal'),
    ('credentials-a', '账号本', 'credentials'),
  ]) {
    raw.execute(
      'INSERT INTO memo_books(id,name,type,storage_mode,created_at,updated_at) '
      'VALUES(?,?,?,?,?,?)',
      [id, name, type, 'local', 1000, 1000],
    );
  }
  for (final (id, book, type, key, at, deleted) in [
    ('a-old', 'normal-a', 'normal', null, 1000, null),
    ('a-mid', 'normal-a', 'normal', null, 2000, null),
    ('a-new', 'normal-a', 'normal', null, 3000, null),
    ('a-tombstone', 'normal-a', 'normal', null, 5000, 6000),
    ('b-new', 'normal-b', 'normal', null, 4000, null),
    ('b-old', 'normal-b', 'normal', null, 1500, null),
    ('card', 'credentials-a', 'credentials', 0, 2500, null),
  ]) {
    raw.execute(
      'INSERT INTO memo_entries(id,memo_book_id,book_type,title,body_format,'
      'body,order_key,created_at,updated_at,deleted_at) '
      'VALUES(?,?,?,?,?,?,?,?,?,?)',
      [
        id,
        book,
        type,
        '标题-$id',
        type == 'normal' ? 'delta_v1' : 'fields_v1',
        type == 'normal'
            ? '{"ops":[{"insert":"保留正文\\n"}]}'
            : '{"fields":[{"label":"账号","value":"demo"}]}',
        key,
        at,
        at,
        deleted,
      ],
    );
  }
}

/// 读出备忘录表结构对象，用于迁移与新建对比。
List<Map<String, Object?>> _memoEntryObjects(sql.Database raw) => [
  for (final row in raw.select(
    "SELECT type,name,tbl_name,sql FROM sqlite_master "
    "WHERE (type='table' AND name='memo_entries') "
    "OR (type IN ('index','trigger') AND tbl_name='memo_entries') "
    "ORDER BY type,name",
  ))
    Map<String, Object?>.from(row),
];

/// 通过真实文件、后台连接与失败回滚验证结构 16 的重建、回填和约束边界。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  setUp(() async {
    resetGlobalTestState();
    directory = await createTestTempDirectory('schema-sixteen-upgrade-');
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
      logger.error('SchemaSixteenTest', '清理测试独占目录失败', error, stack);
      rethrow;
    }
  });

  test('结构15升级到16按更新时间降序回填普通笔记顺序，墓碑与卡片保持原值', () async {
    final file = File(p.join(directory.path, 'from15.sqlite'));
    await createSchemaUpgradeDatabaseFixture(file, 15);
    final raw = sql.sqlite3.open(file.path);
    final db = _database(raw);
    try {
      _seedMemoRows(raw);
      final before = databaseRows(raw);
      await db.customSelect('SELECT 1').get();

      expect(raw.userVersion, currentSchemaVersion);
      final after = databaseRows(raw);
      expect(after['memo_books'], before['memo_books']);
      // 除普通笔记顺序键外，其余列必须与来源逐字段一致。
      final beforeEntries = {
        for (final row in before['memo_entries']!) row['id']: row,
      };
      for (final row in after['memo_entries']!) {
        final source = beforeEntries[row['id']]!;
        expect(
          {
            for (final field in row.keys)
              if (field != 'order_key') field: row[field],
          },
          {
            for (final field in source.keys)
              if (field != 'order_key') field: source[field],
          },
          reason: '回填只修改顺序键',
        );
      }
      final orders = {
        for (final row in after['memo_entries']!) row['id']: row['order_key'],
      };
      expect(orders, {
        // 普通本按 updated_at DESC,id ASC 分配 n-1..0，最新编辑获得最大键。
        'a-old': 0,
        'a-mid': 1,
        'a-new': 2,
        'a-tombstone': null,
        'b-old': 0,
        'b-new': 1,
        'card': 0,
        'memo-entry': null,
      });

      // 仓库展示顺序与升级前的最近编辑顺序一致。
      final repo = MemoRepository(db);
      expect((await repo.getEntries('normal-a')).map((entry) => entry.title), [
        '标题-a-new',
        '标题-a-mid',
        '标题-a-old',
      ]);
      expect((await repo.getEntries('normal-b')).map((entry) => entry.title), [
        '标题-b-new',
        '标题-b-old',
      ]);
      expect((await repo.getEntries('credentials-a')).single.orderKey, 0);

      // 索引与父本不可变触发器按首次建库的同一组语句重建。
      for (final statement in memoEntryObjectsSql) {
        final name = RegExp(
          r'^(?:CREATE (?:UNIQUE )?(?:INDEX|TRIGGER) )(\w+)',
        ).firstMatch(statement)!.group(1)!;
        expect(
          raw.select("SELECT sql FROM sqlite_master WHERE name=?", [
            name,
          ]).single['sql'],
          statement,
        );
      }
      expect(raw.select('PRAGMA foreign_key_check'), isEmpty);
      expect(raw.select('PRAGMA quick_check').single.values.single, 'ok');
    } catch (error, stack) {
      logger.error('SchemaSixteenTest', '结构15升级到16验证失败', error, stack);
      rethrow;
    } finally {
      await db.close();
      raw.close();
    }
  });

  test('结构15升级后的备忘录结构与新建库完全一致', () async {
    final file = File(p.join(directory.path, 'structure.sqlite'));
    await createSchemaUpgradeDatabaseFixture(file, 15);
    final raw = sql.sqlite3.open(file.path);
    final db = _database(raw);
    final freshRaw = sql.sqlite3.openInMemory();
    final freshDb = _database(freshRaw);
    try {
      await db.customSelect('SELECT 1').get();
      await freshDb.customSelect('SELECT 1').get();
      expect(_memoEntryObjects(raw), _memoEntryObjects(freshRaw));
      expect(
        raw
            .select('PRAGMA table_info(memo_entries)')
            .map((row) => Map<String, Object?>.from(row))
            .toList(),
        freshRaw
            .select('PRAGMA table_info(memo_entries)')
            .map((row) => Map<String, Object?>.from(row))
            .toList(),
      );
      expect(
        raw.select("PRAGMA index_list('memo_entries')").length,
        5,
        reason: '主键/唯一约束自动索引之外还有三个查询索引',
      );
    } catch (error, stack) {
      logger.error('SchemaSixteenTest', '迁移与新建结构一致性验证失败', error, stack);
      rethrow;
    } finally {
      await db.close();
      raw.close();
      await freshDb.close();
      freshRaw.close();
    }
  });

  test('重建后的CHECK允许普通笔记空键与非负键，仍拒绝负键和空卡片顺序', () async {
    final file = File(p.join(directory.path, 'check.sqlite'));
    await createSchemaUpgradeDatabaseFixture(file, 15);
    final raw = sql.sqlite3.open(file.path);
    final db = _database(raw);
    try {
      _seedMemoRows(raw);
      await db.customSelect('SELECT 1').get();
      void insert(String id, String book, String type, int? key) => raw.execute(
        'INSERT INTO memo_entries(id,memo_book_id,book_type,title,body_format,'
        'body,order_key,created_at,updated_at) VALUES(?,?,?,?,?,?,?,?,?)',
        [
          id,
          book,
          type,
          '新增-$id',
          type == 'normal' ? 'delta_v1' : 'fields_v1',
          type == 'normal'
              ? '{"ops":[{"insert":"正文\\n"}]}'
              : '{"fields":[{"label":"账号","value":"demo"}]}',
          key,
          9000,
          9000,
        ],
      );
      insert('normal-null', 'normal-a', 'normal', null);
      insert('normal-zero', 'normal-a', 'normal', 0);
      insert('normal-large', 'normal-a', 'normal', 9223372036854775807);
      insert('card-zero', 'credentials-a', 'credentials', 0);
      expect(
        () => insert('normal-negative', 'normal-a', 'normal', -1),
        throwsA(isA<sql.SqliteException>()),
      );
      expect(
        () => insert('card-null', 'credentials-a', 'credentials', null),
        throwsA(isA<sql.SqliteException>()),
      );
      expect(
        () => insert('card-negative', 'credentials-a', 'credentials', -1),
        throwsA(isA<sql.SqliteException>()),
      );
    } catch (error, stack) {
      logger.error('SchemaSixteenTest', '结构16约束验证失败', error, stack);
      rethrow;
    } finally {
      await db.close();
      raw.close();
    }
  });

  test('重建中途索引或触发器冲突时整体回滚，版本、结构与数据保持来源状态', () async {
    final file = File(p.join(directory.path, 'rollback.sqlite'));
    await createSchemaUpgradeDatabaseFixture(file, 15);
    final raw = sql.sqlite3.open(file.path);
    final db = _database(raw);
    try {
      _seedMemoRows(raw);
      // 把既有查询索引挪到其他表上：重建末尾的同名 CREATE INDEX 冲突，
      // 此时数据拷贝与回填已执行，验证整条迁移链整体回滚。
      raw.execute('DROP INDEX idx_memo_entries_created');
      raw.execute('CREATE INDEX idx_memo_entries_created ON ledgers(name)');
      final before = databaseSnapshot(raw);
      await expectLater(
        db.customSelect('SELECT 1').get(),
        throwsA(
          predicate<Object>(
            (error) => error.toString().contains('idx_memo_entries_created'),
          ),
        ),
      );
      expect(databaseSnapshot(raw), before);
    } catch (error, stack) {
      logger.error('SchemaSixteenTest', '结构16失败回滚验证失败', error, stack);
      rethrow;
    } finally {
      await db.close();
      raw.close();
    }
  });

  test('旧15客户端打开16库安全拒绝，版本、结构与数据均不改写', () async {
    final file = File(p.join(directory.path, 'old-client.sqlite'));
    await createSchemaUpgradeDatabaseFixture(file, 15);
    final seeded = sql.sqlite3.open(file.path);
    try {
      _seedMemoRows(seeded);
    } finally {
      seeded.close();
    }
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
      logger.error('SchemaSixteenTest', '旧15客户端拒绝打开验证失败', error, stack);
      rethrow;
    } finally {
      await oldClient.close();
      raw.close();
    }
  });
}
