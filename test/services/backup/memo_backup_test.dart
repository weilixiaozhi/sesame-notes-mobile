import 'dart:io';
import 'dart:convert';
import 'package:drift/drift.dart' as d;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/data/db.dart';
import 'package:sesame_notes/data/models/memo.dart';
import 'package:sesame_notes/data/models/memo_fields.dart';
import 'package:sesame_notes/data/repositories/local/memo_repository.dart';
import 'package:sesame_notes/features/settings/domain/backup_manifest.dart';
import 'package:sesame_notes/features/settings/infrastructure/backup_recovery_repository.dart';
import 'package:sesame_notes/features/settings/infrastructure/local_backup_service.dart';
import 'package:sesame_notes/features/settings/infrastructure/backup_import_service.dart';
import 'package:sesame_notes/core/logging/logger_service.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import '../../helpers/schema_upgrade_database_fixture.dart';
import '../../helpers/test_isolation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('备份清单拒绝日记本类型', () {
    expect(
      () => ManifestMemoBook.fromJson({'type': 'diary', 'entry_count': 0}),
      throwsFormatException,
    );
  });
  late Directory dir;
  late SesameDatabase db;
  late MemoRepository repo;
  late LocalBackupService service;
  String? account;
  var generation = 0;
  const bookId = '11111111-1111-4111-8111-111111111111';
  const entryId = '22222222-2222-4222-8222-222222222222';
  final now = DateTime.utc(2026, 9, 8, 1, 2, 3, 456);
  setUp(() async {
    resetGlobalTestState();
    await logger.clear();
    dir = await (Directory(
      'Temp',
    )..createSync(recursive: true)).createTemp('memo-backup-test-');
    final file = File('${dir.path}/live.sqlite');
    db = SesameDatabase.withExecutor(NativeDatabase(file));
    account = null;
    generation = 0;
    repo = MemoRepository(
      db,
      accountIdGetter: () => account,
      generationGetter: () => generation,
    );
    service = LocalBackupService(
      databaseFile: file,
      backupDir: Directory('${dir.path}/backups'),
      accountIdGetter: () => account,
      sessionGenerationGetter: () => generation,
    );
    await repo.createBook(
      id: bookId,
      name: '卡片',
      type: 'credentials',
      createdAt: now,
      updatedAt: now,
    );
    await repo.saveEntry(
      MemoEntry(
        id: entryId,
        memoBookId: bookId,
        bookType: 'credentials',
        title: '账号',
        bodyJson: encodeMemoFields(const [
          MemoField(label: '账号', value: ' \u0000 user '),
          MemoField(label: '密码', value: ' \u0000🔑\n '),
        ]),
        createdAt: now,
        updatedAt: now,
      ),
      await repo.target(bookId),
      preserveTimes: true,
    );
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
    await logger.clear();
  });
  test('取消不落文件；确认计数绑定快照；自动不提示；读取原始密码与毫秒时间', () async {
    await expectLater(
      service.createBackup(
        db: db,
        confirm: (snapshot) async {
          expect(snapshot.manifest.memoCardCount, 1);
          return false;
        },
      ),
      throwsStateError,
    );
    expect(await service.listBackups(), isEmpty);
    final file = await service.createBackup(
      db: db,
      confirm: (snapshot) async {
        expect(snapshot.manifest.memoCardCount, 1);
        await repo.deleteEntry(entryId, await repo.target(bookId));
        return true;
      },
    );
    final frame = BackupPayloadCodec.decode(await file.readAsBytes());
    final manifest = BackupManifestCodec.decodeJson(frame.manifestJson);
    final sqlite = await File(
      '${dir.path}/read.sqlite',
    ).writeAsBytes(frame.sqliteBytes);
    final read = BackupRecoveryRepository.open(sqlite.path);
    try {
      read.validateMemoManifest(manifest);
      expect(
        read.listMemoEntries(bookId).single.fields[1].value,
        ' \u0000🔑\n ',
      );
      expect(read.listMemoEntries(bookId).single.createdAt, now);
    } finally {
      read.close();
    }
    await service.createBackup(
      db: db,
      trigger: BackupTrigger.automatic,
      confirm: (_) async => throw StateError('must not prompt'),
    );
  });
  test('快照过滤另一账号正文及空闲页，换号或下载未完成拒绝交付', () async {
    const foreign = '33333333-3333-4333-8333-333333333333';
    await db
        .into(db.memoBooks)
        .insert(
          MemoBooksCompanion.insert(
            id: foreign,
            name: 'FOREIGN_PASSWORD_SENTINEL',
            type: 'normal',
            storageMode: const d.Value('cloud'),
            scopeAccountId: const d.Value('other'),
            syncId: const d.Value('foreign-sync'),
            serverRevision: const d.Value(1),
            fullCursor: const d.Value('1'),
            createdAt: now,
            updatedAt: now,
          ),
        );
    final file = await service.createBackup(
      db: db,
      trigger: BackupTrigger.automatic,
    );
    expect(
      latin1
          .decode(await file.readAsBytes())
          .contains('FOREIGN_PASSWORD_SENTINEL'),
      isFalse,
    );
    await expectLater(
      service.createBackup(
        db: db,
        confirm: (_) async {
          generation++;
          return true;
        },
      ),
      throwsStateError,
    );
    account = 'other';
    await (db.update(db.memoBooks)..where((b) => b.id.equals(foreign))).write(
      const MemoBooksCompanion(fullCursor: d.Value(null)),
    );
    await expectLater(
      service.createBackup(db: db, trigger: BackupTrigger.automatic),
      throwsStateError,
    );
  });
  test('整本恢复原值原时间，预览后子项变化整批回滚；隐藏现场转独立副本', () async {
    final file = await service.createBackup(
      db: db,
      trigger: BackupTrigger.automatic,
    );
    final importer = BackupImportService(tempDirOverride: dir);
    final session = await importer.openBackup(backupFile: file);
    try {
      session.memoBookDecisions[bookId] = RecoveryDecision.restoreLocal;
      session.memoTargetSnapshots.addAll(
        await importer.captureMemoTargets(db, [bookId]),
      );
      await repo.renameBook(await repo.target(bookId), 'changed');
      await expectLater(
        importer.apply(session: session, liveDb: db, localSelfId: 'local'),
        throwsStateError,
      );
      expect((await repo.getBook(bookId))!.name, 'changed');
      session.memoTargetSnapshots.addAll(
        await importer.captureMemoTargets(db, [bookId]),
      );
      final result = await importer.apply(
        session: session,
        liveDb: db,
        localSelfId: 'local',
      );
      expect(result.memoBookResults[bookId], bookId);
      expect((await repo.getBook(bookId))!.name, '卡片');
      expect(
        (await repo.getEntries(bookId)).single.fields[1].value,
        ' \u0000🔑\n ',
      );
      expect((await repo.getEntries(bookId)).single.createdAt, now);
      await (db.update(db.memoBooks)..where((b) => b.id.equals(bookId))).write(
        const MemoBooksCompanion(isHidden: d.Value(true)),
      );
      session.memoTargetSnapshots.addAll(
        await importer.captureMemoTargets(db, [bookId]),
      );
      final copy = await importer.apply(
        session: session,
        liveDb: db,
        localSelfId: 'local',
      );
      expect(copy.memoBookResults[bookId], isNot(bookId));
      expect((await repo.getBooks()).single.id, copy.memoBookResults[bookId]);
      expect(
        (await (db.select(
          db.memoBooks,
        )..where((b) => b.id.equals(bookId))).getSingle()).isHidden,
        isTrue,
      );
    } finally {
      await session.close();
    }
  });
  test('结构15旧备份恢复时迁移回填普通笔记顺序并保持原视觉顺序', () async {
    const noteBookId = '44444444-4444-4444-8444-444444444444';
    final ids = [
      '55555555-5555-4555-8555-555555555555',
      '66666666-6666-4666-8666-666666666666',
      '77777777-7777-4777-8777-777777777777',
    ];
    await repo.createBook(
      id: noteBookId,
      name: '笔记',
      type: 'normal',
      createdAt: now,
      updatedAt: now,
    );
    final noteTarget = await repo.target(noteBookId);
    // 结构 16 的显式顺序键 2/1/0 与编辑时间一致；旧结构会丢弃该列，恢复时按编辑时间回填。
    for (final (index, id) in ids.indexed) {
      await repo.saveEntry(
        MemoEntry(
          id: id,
          memoBookId: noteBookId,
          bookType: 'normal',
          title: '笔记${2 - index}',
          bodyJson: '{"ops":[{"insert":"正文\\n"}]}',
          orderKey: 2 - index,
          createdAt: now.subtract(Duration(hours: index)),
          updatedAt: now.subtract(Duration(hours: index)),
        ),
        noteTarget,
        preserveTimes: true,
      );
    }
    expect((await repo.getEntries(noteBookId)).map((entry) => entry.id), ids);

    final file = await service.createBackup(
      db: db,
      trigger: BackupTrigger.automatic,
    );
    // 反向重建为结构 15 备份：普通笔记顺序键只允许为空，恢复时由隔离副本迁移回填。
    final frame = BackupPayloadCodec.decode(await file.readAsBytes());
    final legacySqlite = File('${dir.path}/legacy15.sqlite');
    await legacySqlite.writeAsBytes(frame.sqliteBytes);
    final raw = sql.sqlite3.open(legacySqlite.path);
    try {
      downgradeMemoEntriesToLegacyStructure(raw);
      raw.execute('PRAGMA user_version=15');
    } finally {
      raw.close();
    }
    final manifest = BackupManifest.fromJson({
      ...BackupManifestCodec.decodeJson(frame.manifestJson).toJson(),
      'db_schema_version': 15,
    });
    final legacyBackup = File('${dir.path}/legacy15.snbak');
    await legacyBackup.writeAsBytes(
      BackupPayloadCodec.encode(
        BackupManifestCodec.encodeJson(manifest),
        await legacySqlite.readAsBytes(),
      ),
    );

    final importer = BackupImportService(tempDirOverride: dir);
    final session = await importer.openBackup(backupFile: legacyBackup);
    try {
      expect(session.manifest.dbSchemaVersion, 15);
      session.memoBookDecisions[noteBookId] = RecoveryDecision.restoreLocal;
      session.memoTargetSnapshots.addAll(
        await importer.captureMemoTargets(db, [noteBookId]),
      );
      final result = await importer.apply(
        session: session,
        liveDb: db,
        localSelfId: 'local',
      );
      expect(result.memoBookResults[noteBookId], noteBookId);
      final restored = await repo.getEntries(noteBookId);
      expect(restored.map((entry) => entry.id), ids, reason: '恢复后视觉顺序与备份前一致');
      expect(restored.map((entry) => entry.orderKey), [2, 1, 0]);
    } finally {
      await session.close();
    }
  });
}
