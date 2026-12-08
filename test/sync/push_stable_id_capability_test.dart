import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' as d;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_api_client/sesame_api_client.dart';
import 'package:sesame_notes/data/db.dart' hide Transaction;
import 'package:sesame_notes/data/repositories/local/memo_repository.dart';
import 'package:sesame_notes/sync/sync_service.dart';

import '../helpers/test_isolation.dart';

const account = 'user-a';
const ledgerId = 'b27e759f-c9eb-49c4-b9f7-dffcd95c6235';
const ledgerBinding = '32479a53-fbb4-4155-9865-850aa191dcd4';
const transactionId = '3c0d0f14-04aa-4c11-bbf8-f0358ab1b9d7';
const memberId = '1527ffc3-6087-5b6b-99c6-c6837a5db1b6';
const splitId = '40000000-0000-4000-8000-000000000001';
const memoBookId = 'a0000000-0000-4000-8000-000000000001';
const memoBinding = 'b0000000-0000-4000-8000-000000000001';
const memoEntryId = 'c0000000-0000-4000-8000-000000000001';
const fieldId = 'd0000000-0000-4000-8000-000000000001';
final instant = DateTime.utc(2026, 11, 1, 8);

/// 记录真实上传字节并逐条确认，覆盖生成客户端到 HTTP 的完整序列化路径。
class _PushAdapter implements HttpClientAdapter {
  final List<Map<String, dynamic>> changes = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = jsonDecode(options.data as String) as Map<String, dynamic>;
    final sent = (body['changes'] as List).cast<Map<String, dynamic>>();
    changes.addAll(sent);
    return ResponseBody.fromString(
      jsonEncode({
        'server_cursor': '100',
        'outcomes': [
          for (final change in sent)
            {
              'mutation_id': change['mutation_id'],
              'entity_id': change['entity_id'],
              'status': 'accepted',
              'change_id': '100',
              'revision': (change['base_revision'] as int? ?? 0) + 1,
              'sync_id': change['sync_id'] ?? ledgerBinding,
            },
        ],
      }),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SesameDatabase db;
  late SesameApiClient client;
  late _PushAdapter adapter;
  late bool stableIds;

  setUp(() {
    resetGlobalTestState();
    stableIds = false;
    db = SesameDatabase.withExecutor(NativeDatabase.memory());
    adapter = _PushAdapter();
    client = SesameApiClient(basePathOverride: 'https://push.test');
    client.dio.httpClientAdapter = adapter;
  });

  tearDown(() async {
    client.dio.close(force: true);
    await db.close();
  });

  SyncService buildService() => SyncService(
    client: client,
    db: db,
    deviceId: 'device',
    memoRepository: MemoRepository(db),
    currentAccountIdGetter: () => account,
    supportsStableIds: () => stableIds,
  );

  Future<void> seedPendingChanges() async {
    await db
        .into(db.ledgers)
        .insert(
          LedgersCompanion.insert(
            id: ledgerId,
            name: '家庭账本',
            storageMode: const d.Value('cloud'),
            scopeAccountId: const d.Value(account),
            ownerAccountId: const d.Value(account),
            syncId: const d.Value(ledgerBinding),
            updatedAt: instant,
          ),
        );
    await db
        .into(db.transactions)
        .insert(
          TransactionsCompanion.insert(
            id: transactionId,
            ledgerId: ledgerId,
            txType: 'expense',
            amount: '100',
            happenedAt: instant,
            currencyCode: 'CNY',
            nativeAmount: '100',
            aaMode: const d.Value(2),
            createdAt: instant,
            updatedAt: instant,
          ),
        );
    await db
        .into(db.transactionSplits)
        .insert(
          TransactionSplitsCompanion.insert(
            transactionId: transactionId,
            splitId: const d.Value(splitId),
            memberId: memberId,
            amount: '100',
          ),
        );
    await db
        .into(db.syncChanges)
        .insert(
          SyncChangesCompanion.insert(
            entityType: 'transaction',
            entityId: transactionId,
            ledgerId: const d.Value(ledgerId),
            action: 'upsert',
            payload: jsonEncode({
              'tx_type': 'expense',
              'amount': '100',
              'happened_at': instant.toIso8601String(),
              'note': '分摊能力',
              'category_id': null,
              'currency_code': 'CNY',
              'native_amount': '100',
              'recurring_id': null,
              'occurrence_date': null,
              'created_by_member_id': null,
              'last_edited_by_member_id': null,
              'payer_member_id': null,
              'aa_mode': '2',
              'splits': [
                {'id': splitId, 'member_id': memberId, 'amount': '100'},
              ],
              'last_edited_at': null,
            }),
            updatedAt: instant,
            mutationId: 'm-transaction',
            accountId: const d.Value(account),
          ),
        );

    final body = {
      'fields': [
        {'label': '邮箱', 'value': 'someone@example.com', 'id': fieldId},
      ],
    };
    await db
        .into(db.memoBooks)
        .insert(
          MemoBooksCompanion.insert(
            id: memoBookId,
            name: '账号卡片',
            type: 'credentials',
            storageMode: const d.Value('cloud'),
            scopeAccountId: const d.Value(account),
            syncId: const d.Value(memoBinding),
            serverRevision: const d.Value(1),
            fullCursor: const d.Value('1'),
            createdAt: instant,
            updatedAt: instant,
          ),
        );
    await db
        .into(db.memoEntries)
        .insert(
          MemoEntriesCompanion.insert(
            id: memoEntryId,
            memoBookId: memoBookId,
            bookType: 'credentials',
            title: '邮箱',
            bodyFormat: const d.Value('fields_v1'),
            body: d.Value(jsonEncode(body)),
            orderKey: const d.Value(0),
            serverRevision: const d.Value(1),
            createdAt: instant,
            updatedAt: instant,
          ),
        );
    await db
        .into(db.syncChanges)
        .insert(
          SyncChangesCompanion.insert(
            entityType: 'memo_entry',
            entityId: memoEntryId,
            memoBookId: const d.Value(memoBookId),
            action: 'upsert',
            payload: jsonEncode({
              'book_type': 'credentials',
              'title': '邮箱',
              'body_format': 'fields_v1',
              'body': body,
              'order_key': '0',
              'created_at': instant.toIso8601String(),
              'updated_at': instant.toIso8601String(),
            }),
            updatedAt: instant,
            mutationId: 'm-memo',
            accountId: const d.Value(account),
          ),
        );
  }

  Map<String, dynamic> sentPayload(String entityType) {
    final change = adapter.changes.singleWhere(
      (item) => item['entity_type'] == entityType,
    );
    final payload = change['payload'];
    expect(payload, isA<Map<String, dynamic>>());
    return payload as Map<String, dynamic>;
  }

  test('能力未知时上报正文不含分摊与字段 id，本地与队列仍保留稳定标识', () async {
    await seedPendingChanges();

    // 能力门控只作用于上传正文；本地待推载荷保留完整稳定标识。
    final queued = await db.select(db.syncChanges).get();
    expect(
      queued.where((row) => row.entityType == 'transaction').single.payload,
      contains(splitId),
    );
    expect(
      queued.where((row) => row.entityType == 'memo_entry').single.payload,
      contains(fieldId),
    );

    await buildService().push();

    final splits = (sentPayload('transaction')['splits'] as List)
        .cast<Map<String, dynamic>>();
    expect(splits.single.containsKey('id'), isFalse);
    expect(splits.single['member_id'], memberId);

    final body = sentPayload('memo_entry')['body'] as Map<String, dynamic>;
    final fields = (body['fields'] as List).cast<Map<String, dynamic>>();
    expect(fields.single.containsKey('id'), isFalse);
    expect(fields.single['label'], '邮箱');

    // 本地实体保留稳定标识，本地 UI 与服务端升级后的收敛不受影响。
    final localSplit = await db.select(db.transactionSplits).getSingle();
    expect(localSplit.splitId, splitId);
    final localBody =
        jsonDecode((await db.select(db.memoEntries).getSingle()).body!)
            as Map<String, dynamic>;
    expect((localBody['fields'] as List).single, containsPair('id', fieldId));
  });

  test('服务端回显支持稳定标识时上报分摊与字段 id', () async {
    stableIds = true;
    await seedPendingChanges();

    await buildService().push();

    final splits = (sentPayload('transaction')['splits'] as List)
        .cast<Map<String, dynamic>>();
    expect(splits.single['id'], splitId);
    final body = sentPayload('memo_entry')['body'] as Map<String, dynamic>;
    final fields = (body['fields'] as List).cast<Map<String, dynamic>>();
    expect(fields.single['id'], fieldId);
  });
}
