import 'package:drift/drift.dart' as d;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sesame_notes/data/db.dart';
import 'package:sesame_notes/sync/storage/change_recorder_impl.dart';
import 'package:sesame_notes/sync/storage/orphan_sync_changes.dart';

import '../helpers/bound_ledger_seed.dart';

void main() {
  late SesameDatabase db;

  setUp(() {
    db = SesameDatabase.withExecutor(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  /// 插入一条无账号归属的变更行，模拟账号刚被清空、页面仍持有旧本 id 的竞态。
  Future<int> insertOrphanChange({
    required String entityType,
    required String entityId,
    String? ledgerId,
    String? dayBookId,
    String? memoBookId,
    String? fitnessSpaceId,
  }) async {
    return db
        .into(db.syncChanges)
        .insert(
          SyncChangesCompanion.insert(
            entityType: entityType,
            entityId: entityId,
            ledgerId: d.Value(ledgerId),
            dayBookId: d.Value(dayBookId),
            memoBookId: d.Value(memoBookId),
            fitnessSpaceId: d.Value(fitnessSpaceId),
            action: 'upsert',
            payload: '{}',
            updatedAt: DateTime.utc(2026),
            mutationId: 'mutation-${DateTime.now().microsecondsSinceEpoch}',
          ),
        );
  }

  test('无归属变更只认领父本属于当前账号的云本', () async {
    await seedBoundLedger(db, accountId: 'user-a', id: 'cloud-a', name: 'A 云本');
    await seedBoundLedger(db, accountId: 'user-b', id: 'cloud-b', name: 'B 云本');
    final ownId = await insertOrphanChange(
      entityType: 'transaction',
      entityId: 'tx-a',
      ledgerId: 'cloud-a',
    );
    final otherId = await insertOrphanChange(
      entityType: 'transaction',
      entityId: 'tx-b',
      ledgerId: 'cloud-b',
    );
    await db
        .into(db.ledgers)
        .insert(
          LedgersCompanion.insert(
            id: 'local-1',
            name: '本机本',
            updatedAt: DateTime.utc(2026),
          ),
        );
    final localId = await insertOrphanChange(
      entityType: 'transaction',
      entityId: 'tx-local',
      ledgerId: 'local-1',
    );

    final claimed = await claimOrphanSyncChanges(db, accountId: 'user-a');

    expect(claimed, 1);
    final rows = {
      for (final row in await db.select(db.syncChanges).get()) row.id: row,
    };
    expect(rows[ownId]!.accountId, 'user-a');
    expect(rows[otherId]!.accountId, isNull, reason: '他账号云本不能被当前账号认领');
    expect(rows[localId]!.accountId, isNull, reason: '本机本不参与同步，不能误认领');
  });

  test('账本、日子与备忘录父本按各自账号域认领', () async {
    await seedBoundLedger(db, accountId: 'user-a', id: 'cloud-a', name: 'A 云本');
    final now = DateTime.utc(2026);
    await db
        .into(db.dayBooks)
        .insert(
          DayBooksCompanion.insert(
            id: 'day-a',
            name: '日子',
            storageMode: const d.Value('cloud'),
            scopeAccountId: const d.Value('user-a'),
            serverRevision: const d.Value(0),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.memoBooks)
        .insert(
          MemoBooksCompanion.insert(
            id: 'memo-a',
            name: '备忘录',
            type: 'normal',
            storageMode: const d.Value('cloud'),
            scopeAccountId: const d.Value('user-a'),
            serverRevision: const d.Value(0),
            createdAt: now,
            updatedAt: now,
          ),
        );
    final ledgerChange = await insertOrphanChange(
      entityType: 'ledger',
      entityId: 'cloud-a',
    );
    final dayChange = await insertOrphanChange(
      entityType: 'day_event',
      entityId: 'event-a',
      dayBookId: 'day-a',
    );
    final memoChange = await insertOrphanChange(
      entityType: 'memo_entry',
      entityId: 'entry-a',
      memoBookId: 'memo-a',
    );

    expect(await claimOrphanSyncChanges(db, accountId: 'user-a'), 3);

    final rows = {
      for (final row in await db.select(db.syncChanges).get()) row.id: row,
    };
    expect(rows[ledgerChange]!.accountId, 'user-a');
    expect(rows[dayChange]!.accountId, 'user-a');
    expect(rows[memoChange]!.accountId, 'user-a');
  });

  test('父本缺失或已删除的变更保留原样，不猜测账号归属', () async {
    final changeId = await insertOrphanChange(
      entityType: 'transaction',
      entityId: 'tx-missing',
      ledgerId: 'missing-ledger',
    );

    expect(await claimOrphanSyncChanges(db, accountId: 'user-a'), 0);
    final row = await (db.select(
      db.syncChanges,
    )..where((c) => c.id.equals(changeId))).getSingle();
    expect(row.accountId, isNull);
  });

  test('记录器拒绝在账号缺失时登记云端本变更，本机本照常写入', () async {
    await seedBoundLedger(db, accountId: 'user-a', id: 'cloud-a', name: 'A 云本');
    await db
        .into(db.ledgers)
        .insert(
          LedgersCompanion.insert(
            id: 'local-1',
            name: '本机本',
            updatedAt: DateTime.utc(2026),
          ),
        );
    final recorder = ChangeRecorderImpl(db, accountIdGetter: () => null);

    await expectLater(
      recorder.recordLedgerChange(
        entityType: 'transaction',
        entityId: 'tx-a',
        ledgerId: 'cloud-a',
        action: 'upsert',
        payload: '{}',
        updatedAt: DateTime.utc(2026),
      ),
      throwsStateError,
    );
    expect(await db.select(db.syncChanges).get(), isEmpty);

    await recorder.recordLedgerChange(
      entityType: 'transaction',
      entityId: 'tx-local',
      ledgerId: 'local-1',
      action: 'upsert',
      payload: '{}',
      updatedAt: DateTime.utc(2026),
    );
    final row = await db.select(db.syncChanges).getSingle();
    expect(row.accountId, isNull);
    expect(row.ledgerId, 'local-1');
  });
}
