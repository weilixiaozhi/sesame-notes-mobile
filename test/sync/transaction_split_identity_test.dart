import 'package:drift/drift.dart' as d;
import 'package:drift/native.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sesame_api_client/sesame_api_client.dart';
import 'package:sesame_notes/data/db.dart'
    hide Transaction, Category, RecurringTransaction, ExchangeRateOverride;
import 'package:sesame_notes/data/repositories/local/local_repository.dart';
import 'package:sesame_notes/sync/storage/change_recorder_impl.dart';
import 'package:sesame_notes/sync/sync_service.dart';

import '../helpers/test_isolation.dart';

/// 只替代 HTTP 传输；拉取投影、分摊写入与游标提交使用真实实现。
class _SyncApi extends Mock implements SyncApi {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SesameDatabase db;
  late LocalRepository repo;
  late SyncService service;
  late _SyncApi api;
  late String ledgerId;

  const transactionId = '30000000-0000-4000-8000-000000000001';
  const memberId = '20000000-0000-4000-8000-000000000011';
  const splitId = '40000000-0000-4000-8000-000000000001';
  final firstEditedAt = DateTime.utc(2026, 9, 1);
  final secondEditedAt = DateTime.utc(2026, 9, 2);

  /// 服务端交易快照；分摊由调用方决定是否携带稳定 id。
  Map<String, dynamic> transactionPayload({
    required int revision,
    required DateTime editedAt,
    required String note,
    required List<Map<String, dynamic>> splits,
  }) => {
    'id': transactionId,
    'ledger_id': ledgerId,
    'tx_type': 'expense',
    'amount': '100',
    'happened_at': firstEditedAt.toIso8601String(),
    'note': note,
    'category_id': null,
    'category_name': null,
    'category_kind': null,
    'currency_code': 'CNY',
    'native_amount': '100',
    'recurring_id': null,
    'occurrence_date': null,
    'created_by_member_id': null,
    'last_edited_by_member_id': null,
    'payer_member_id': null,
    'aa_mode': '2',
    'splits': splits,
    'revision': revision,
    'last_edited_at': null,
    'updated_at': editedAt.toIso8601String(),
    'created_at': firstEditedAt.toIso8601String(),
  };

  /// 把真实协议事件交给同步服务，断言投影与游标提交均完成。
  Future<void> pull(
    Map<String, dynamic> payload, {
    required int cursor,
    required DateTime envelopeTime,
  }) async {
    final page = standardSerializers.deserializeWith(
      GetSyncPull200Response.serializer,
      {
        'changes': [
          {
            'change_id': '$cursor',
            'entity_type': 'transaction',
            'entity_id': transactionId,
            'ledger_id': ledgerId,
            'action': 'upsert',
            'payload': payload,
            'updated_at': envelopeTime.toIso8601String(),
            'device_id': '10000000-0000-4000-8000-000000000005',
            'mutation_id': '10000000-0000-4000-8000-000000000006',
          },
        ],
        'server_cursor': '$cursor',
        'has_more': false,
      },
    )!;
    when(() => api.getSyncPull(since: any(named: 'since'))).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(path: '/api/v1/sync/pull'),
        statusCode: 200,
        data: page,
      ),
    );
    expect(await service.pull(), 1);
    expect(await db.select(db.syncPullErrors).get(), isEmpty);
  }

  setUp(() async {
    resetGlobalTestState();
    db = SesameDatabase.withExecutor(NativeDatabase.memory());
    api = _SyncApi();
    repo = LocalRepository(
      db,
      changeTracker: ChangeRecorderImpl(db, accountIdGetter: () => 'account'),
      accountIdGetter: () => 'account',
    );
    service = SyncService(
      client: SesameApiClient(),
      db: db,
      deviceId: 'device',
      apiOverride: api,
      currentAccountIdGetter: () => 'account',
    );
    ledgerId = await repo.createLedger(name: '分摊标识账本', storageMode: 'cloud');
    await (db.update(
      db.ledgers,
    )..where((row) => row.id.equals(ledgerId))).write(
      const LedgersCompanion(
        syncId: d.Value('10000000-0000-4000-8000-000000000007'),
      ),
    );
  });

  tearDown(() => db.close());

  test('拉取服务端分摊 id 落库；旧载荷无 id 时按成员保留本地稳定标识', () async {
    await pull(
      transactionPayload(
        revision: 1,
        editedAt: firstEditedAt,
        note: '创建',
        splits: [
          {'id': splitId, 'member_id': memberId, 'amount': '100'},
        ],
      ),
      cursor: 1,
      envelopeTime: firstEditedAt,
    );
    final created = await db.select(db.transactionSplits).getSingle();
    expect(created.splitId, splitId);

    // 旧服务端载荷不带分摊 id：按成员匹配本地已保存行，稳定标识不能丢失。
    await pull(
      transactionPayload(
        revision: 2,
        editedAt: secondEditedAt,
        note: '旧载荷更新',
        splits: [
          {'member_id': memberId, 'amount': '80'},
        ],
      ),
      cursor: 2,
      envelopeTime: secondEditedAt,
    );
    final updated = await db.select(db.transactionSplits).getSingle();
    expect(updated.splitId, splitId);
    expect(updated.amount, '80');
  });
}
