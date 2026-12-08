import '../helpers/sync_response.dart';
import 'dart:convert';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:drift/drift.dart' as d;
import 'package:drift/native.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sesame_api_client/sesame_api_client.dart';

import 'package:one_of/any_of.dart';

import 'package:sesame_notes/sync/storage/change_recorder_impl.dart';
import 'package:sesame_notes/sync/sync_service.dart';
import 'package:sesame_notes/data/db.dart';

import '../helpers/test_isolation.dart';

class MockSyncApi extends Mock implements SyncApi {}

/// 构造增量同步事件的 JSON payload。
MapBuilder<String, JsonObject?> _eventPayload(Map<String, Object?> data) =>
    MapBuilder<String, JsonObject?>({
      for (final entry in data.entries)
        entry.key: entry.value == null ? null : JsonObject(entry.value),
    });

/// 构造一条远端 upsert 事件，统一验证各实体的 tombstone 复活契约。
GetSyncPull200ResponseChangesInner _upsertEvent({
  required String changeId,
  required GetSyncPull200ResponseChangesInnerEntityTypeEnum entityType,
  required String entityId,
  required Map<String, Object?> payload,
  required DateTime updatedAt,
  String? ledgerId,
}) => GetSyncPull200ResponseChangesInner((builder) {
  builder
    ..changeId = changeId
    ..entityType = entityType
    ..entityId = entityId
    ..action = GetSyncPull200ResponseChangesInnerActionEnum.upsert
    ..mutationId = 'remote-$entityId'
    ..payload = _eventPayload({
      ...payload,
      if (entityType ==
              GetSyncPull200ResponseChangesInnerEntityTypeEnum.ledger ||
          entityType ==
              GetSyncPull200ResponseChangesInnerEntityTypeEnum.category)
        'owner_id': 'user-a',
    })
    ..updatedAt = updatedAt
    ..deviceId = 'remote-device';
  if (ledgerId != null) builder.ledgerId = ledgerId;
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => resetGlobalTestState());

  late SesameDatabase db;
  late MockSyncApi api;

  for (final type in ['income', 'transfer', 'invalid', null]) {
    for (final entity in [
      GetSyncPull200ResponseChangesInnerEntityTypeEnum.category,
      GetSyncPull200ResponseChangesInnerEntityTypeEnum.transaction,
      GetSyncPull200ResponseChangesInnerEntityTypeEnum.recurringTransaction,
    ]) {
      test('同步拒绝 ${entity.name} 非法类型 $type 并保持游标', () async {
        final now = DateTime.utc(2026, 9, 6);
        await db
            .into(db.ledgers)
            .insert(
              LedgersCompanion.insert(
                id: 'expense-ledger',
                name: '账本',
                updatedAt: now,
                storageMode: const d.Value('cloud'),
                scopeAccountId: const d.Value('user-a'),
                ownerAccountId: const d.Value('user-a'),
                syncId: const d.Value('sync-expense'),
              ),
            );
        final category =
            entity == GetSyncPull200ResponseChangesInnerEntityTypeEnum.category;
        final event = _upsertEvent(
          changeId: '1',
          entityType: entity,
          entityId: 'invalid-entity',
          ledgerId: category ? null : 'expense-ledger',
          updatedAt: now,
          payload: {
            (category ? 'kind' : 'tx_type'): ?type,
            'name': '分类',
            'sort_order': 0,
            'level': 1,
            'ledger_id': 'expense-ledger',
            'amount': '1',
            'native_amount': '1',
            'currency_code': 'CNY',
            'happened_at': now.toIso8601String(),
            'start_date': now.toIso8601String(),
            'frequency': 'monthly',
            'created_at': now.toIso8601String(),
            'updated_at': now.toIso8601String(),
            'revision': 1,
          },
        );
        when(() => api.getSyncPull(since: any(named: 'since'))).thenAnswer(
          (invocation) async => Response(
            requestOptions: RequestOptions(path: '/sync/pull'),
            statusCode: 200,
            data: GetSyncPull200Response(
              (b) => b
                ..changes = ListBuilder([event])
                ..serverCursor = '1'
                ..hasMore = false,
            ),
          ),
        );
        await expectLater(
          SyncService(
            client: SesameApiClient(),
            db: db,
            deviceId: 'expense-test',
            apiOverride: api,
            currentAccountIdGetter: () => 'user-a',
          ).pull(),
          throwsA(isA<FormatException>()),
        );
        expect(await db.select(db.categories).get(), isEmpty);
        expect(await db.select(db.transactions).get(), isEmpty);
        expect(await db.select(db.recurringTransactions).get(), isEmpty);
        final state = await db.select(db.syncState).getSingleOrNull();
        expect(state?.serverCursor ?? '0', '0');
      });
    }
  }

  setUp(() {
    db = SesameDatabase.withExecutor(NativeDatabase.memory());
    api = MockSyncApi();
    // mocktail 需要为不可空参数注册 fallback 值（仅占位，不会被交互）
    registerFallbackValue(
      PostSyncPushRequest(
        (b) => b
          ..deviceId = 'dummy'
          ..changes = BuiltList<PostSyncPushRequestChangesInner>([
            PostSyncPushRequestChangesInner(
              (b) => b
                ..anyOf = AnyOf1<PostSyncPushRequestChangesInnerAnyOf2>(
                  value: PostSyncPushRequestChangesInnerAnyOf2(
                    (b) => b
                      ..anyOf = AnyOf1<PostSyncPushRequestChangesInnerAnyOf2AnyOf>(
                        value: PostSyncPushRequestChangesInnerAnyOf2AnyOf(
                          (b) => b
                            ..mutationId = 'm'
                            ..entityType =
                                PostSyncPushRequestChangesInnerAnyOf2AnyOfEntityTypeEnum
                                    .ledger
                            ..entityId = 'x'
                            ..ledgerId = 'x'
                            ..action =
                                PostSyncPushRequestChangesInnerAnyOf2AnyOfActionEnum
                                    .upsert
                            ..updatedAt = DateTime.now()
                            ..payload =
                                PostSyncPushRequestChangesInnerAnyOf2AnyOfPayload(
                                  (b) => b
                                    ..name = 'x'
                                    ..currency = 'CNY'
                                    ..monthStartDay = 1
                                    ..aaEnabled = false,
                                ).toBuilder(),
                        ),
                      ),
                  ),
                ),
            ),
          ]).toBuilder(),
      ),
    );
  });

  tearDown(() async => db.close());

  SyncService buildService({required String? Function() accountIdGetter}) {
    final client = SesameApiClient(basePathOverride: 'http://test.local');
    return SyncService(
      client: client,
      db: db,
      deviceId: 'device-1',
      apiOverride: api,
      currentAccountIdGetter: accountIdGetter,
    );
  }

  Future<void> recordChange({required String? accountId}) async {
    final recorder = ChangeRecorderImpl(db, accountIdGetter: () => accountId);
    final updatedAt = DateTime.now().toUtc();
    await recorder.recordLedgerChange(
      entityType: 'ledger',
      entityId: 'ledger-1',
      ledgerId: 'ledger-1',
      action: 'upsert',
      payload:
          '{"name":"x","currency":"CNY","month_start_day":1,"aa_enabled":false,"updated_at":"${updatedAt.toIso8601String()}"}',
      updatedAt: updatedAt,
    );
  }

  test('非法交易载荷在本地有待推送修改时按冲突原样保留，不阻塞拉取', () async {
    final now = DateTime.utc(2026, 9, 6);
    await db
        .into(db.ledgers)
        .insert(
          LedgersCompanion.insert(
            id: 'expense-ledger',
            name: '账本',
            updatedAt: now,
            storageMode: const d.Value('cloud'),
            scopeAccountId: const d.Value('user-a'),
            ownerAccountId: const d.Value('user-a'),
            syncId: const d.Value('sync-expense'),
          ),
        );
    await db
        .into(db.syncChanges)
        .insert(
          SyncChangesCompanion.insert(
            entityType: 'transaction',
            entityId: 'pending-tx',
            ledgerId: const d.Value('expense-ledger'),
            accountId: const d.Value('user-a'),
            action: 'upsert',
            payload: '{"tx_type":"expense"}',
            updatedAt: now,
            mutationId: 'pending',
          ),
        );
    final event = _upsertEvent(
      changeId: '1',
      entityType: GetSyncPull200ResponseChangesInnerEntityTypeEnum.transaction,
      entityId: 'pending-tx',
      ledgerId: 'expense-ledger',
      updatedAt: now,
      payload: {
        'tx_type': 'income',
        'revision': 2,
        'ledger_id': 'expense-ledger',
      },
    );
    when(() => api.getSyncPull(since: any(named: 'since'))).thenAnswer(
      (invocation) async => Response(
        requestOptions: RequestOptions(path: '/sync/pull'),
        statusCode: 200,
        data: GetSyncPull200Response(
          (b) => b
            ..changes = ListBuilder([event])
            ..serverCursor = '1'
            ..hasMore = false,
        ),
      ),
    );

    // 冲突分支不解析交易模型：原始载荷照常保存，非法类型不阻塞整页。
    expect(await buildService(accountIdGetter: () => 'user-a').pull(), 1);
    final conflict = await db.select(db.syncConflicts).getSingle();
    expect(conflict.entityId, 'pending-tx');
    expect(conflict.status, 'OPEN');
    expect(conflict.baseRevision, 0);
    expect(conflict.remoteRevision, 2);
    expect(
      (jsonDecode(conflict.remotePayload) as Map<String, dynamic>)['tx_type'],
      'income',
    );
    expect(await db.select(db.syncChanges).get(), hasLength(1));
    final state = await db.select(db.syncState).getSingle();
    expect(state.serverCursor, '1');
  });

  /// 默认逐条确认真实请求，缺项用例可显式返回空回执集合。
  void mockPushOk({bool acknowledge = true}) {
    when(
      () => api.postSyncPush(
        postSyncPushRequest: any(named: 'postSyncPushRequest'),
      ),
    ).thenAnswer(
      (invocation) async => Response(
        requestOptions: RequestOptions(path: '/sync/push'),
        statusCode: 200,
        data: acknowledge
            ? acknowledgeSyncRequest(
                invocation.namedArguments[#postSyncPushRequest]
                    as PostSyncPushRequest,
              )
            : PostSyncPush200Response(
                (b) => b
                  ..outcomes = BuiltList<PostSyncPush200ResponseOutcomesInner>(
                    [],
                  ).toBuilder()
                  ..serverCursor = '0',
              ),
      ),
    );
  }

  test('账号 A 上下文：只推送 A 的 mutation，其他账号与未登录数据不上传', () async {
    await recordChange(accountId: 'user-a');
    await recordChange(accountId: 'user-b');
    await recordChange(accountId: null);

    mockPushOk();
    final service = buildService(accountIdGetter: () => 'user-a');
    await service.push();

    final captured = verify(
      () => api.postSyncPush(
        postSyncPushRequest: captureAny(named: 'postSyncPushRequest'),
      ),
    ).captured;
    expect(captured, hasLength(1));
    final request = captured.single as PostSyncPushRequest;
    expect(request.changes, hasLength(1), reason: '只推 A 的一条');
  });

  test('账号 A 上下文且 A 无 mutation：不发请求', () async {
    await recordChange(accountId: 'user-b');
    final service = buildService(accountIdGetter: () => 'user-a');
    await service.push();
    verifyNever(
      () => api.postSyncPush(
        postSyncPushRequest: any(named: 'postSyncPushRequest'),
      ),
    );
  });

  test('已注入账号上下文但当前未登录：不推送任何 mutation', () async {
    await recordChange(accountId: 'user-a');
    await recordChange(accountId: 'user-b');
    await recordChange(accountId: null);

    final service = buildService(accountIdGetter: () => null);
    await service.push();

    verifyNever(
      () => api.postSyncPush(
        postSyncPushRequest: any(named: 'postSyncPushRequest'),
      ),
    );
  });

  test('确认响应缺项时拒绝整批确认，保留全部请求与后继', () async {
    await recordChange(accountId: 'user-a');
    await recordChange(accountId: 'user-b');
    mockPushOk(acknowledge: false);
    final service = buildService(accountIdGetter: () => 'user-a');
    await expectLater(service.push(), throwsFormatException);
    final captured = verify(
      () => api.postSyncPush(
        postSyncPushRequest: captureAny(named: 'postSyncPushRequest'),
      ),
    ).captured;
    // 当前账号只发送自己的一条请求，另一账号的同实体意图不能混入。
    expect(captured, hasLength(1));
    final request = captured.single as PostSyncPushRequest;
    expect(request.changes, hasLength(1));
    final pending = await (db.select(
      db.syncChanges,
    )..where((c) => c.pushedAt.isNull())).get();
    // mock 返回空 outcome 列表（不确认推送），两行均保持 pending
    expect(pending, hasLength(2));
  });

  test('pull：各类远端 upsert 必须在当前账号域复活 tombstone', () async {
    final deletedAt = DateTime.utc(2026, 8, 23);
    final updatedAt = DateTime.utc(2026, 8, 24);
    await db
        .into(db.ledgers)
        .insert(
          LedgersCompanion.insert(
            id: 'ledger-a',
            name: '已删除账本',
            storageMode: const d.Value('cloud'),
            scopeAccountId: const d.Value('user-a'),
            ownerAccountId: const d.Value('user-a'),
            updatedAt: deletedAt,
            deletedAt: d.Value(deletedAt),
          ),
        );
    await db
        .into(db.transactions)
        .insert(
          TransactionsCompanion.insert(
            id: 'transaction-a',
            ledgerId: 'ledger-a',
            txType: 'expense',
            amount: '1',
            happenedAt: deletedAt,
            currencyCode: 'CNY',
            nativeAmount: '1',
            serverRevision: const d.Value(1),
            createdAt: deletedAt,
            updatedAt: deletedAt,
            deletedAt: d.Value(deletedAt),
          ),
        );
    await db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: 'category-a',
            name: '已删除分类',
            kind: 'expense',
            level: 1,
            scopeAccountId: const d.Value('user-a'),
            updatedAt: deletedAt,
            deletedAt: d.Value(deletedAt),
          ),
        );
    await db
        .into(db.recurringTransactions)
        .insert(
          RecurringTransactionsCompanion.insert(
            id: 'recurring-a',
            ledgerId: 'ledger-a',
            txType: 'expense',
            amount: '1',
            currencyCode: 'CNY',
            frequency: 'monthly',
            startDate: deletedAt,
            updatedAt: deletedAt,
            deletedAt: d.Value(deletedAt),
          ),
        );
    await db
        .into(db.exchangeRateOverrides)
        .insert(
          ExchangeRateOverridesCompanion.insert(
            id: 'rate-a',
            baseCurrency: 'CNY',
            quoteCurrency: 'USD',
            rate: '7.0',
            scopeAccountId: const d.Value('user-a'),
            updatedAt: deletedAt,
            deletedAt: d.Value(deletedAt),
          ),
        );

    final changes = <GetSyncPull200ResponseChangesInner>[
      _upsertEvent(
        changeId: '1',
        entityType: GetSyncPull200ResponseChangesInnerEntityTypeEnum.ledger,
        entityId: 'ledger-a',
        ledgerId: 'ledger-a',
        updatedAt: updatedAt,
        payload: {
          'sync_id': '77777777-7777-4777-8777-777777777777',
          'name': '云账本',
          'currency': 'CNY',
          'month_start_day': 1,
          'aa_enabled': false,
          'updated_at': updatedAt.toIso8601String(),
        },
      ),
      _upsertEvent(
        changeId: '2',
        entityType:
            GetSyncPull200ResponseChangesInnerEntityTypeEnum.transaction,
        entityId: 'transaction-a',
        ledgerId: 'ledger-a',
        updatedAt: updatedAt,
        payload: {
          'id': 'transaction-a',
          'ledger_id': 'ledger-a',
          'tx_type': 'expense',
          'amount': '2',
          'happened_at': updatedAt.toIso8601String(),
          'currency_code': 'CNY',
          'native_amount': '2',
          'revision': 2,
          'splits': <Object>[],
          'created_at': deletedAt.toIso8601String(),
          'updated_at': updatedAt.toIso8601String(),
        },
      ),
      _upsertEvent(
        changeId: '3',
        entityType: GetSyncPull200ResponseChangesInnerEntityTypeEnum.category,
        entityId: 'category-a',
        updatedAt: updatedAt,
        payload: {
          'name': '餐饮',
          'kind': 'expense',
          'level': 1,
          'sort_order': 0,
          'updated_at': updatedAt.toIso8601String(),
        },
      ),
      _upsertEvent(
        changeId: '4',
        entityType: GetSyncPull200ResponseChangesInnerEntityTypeEnum
            .recurringTransaction,
        entityId: 'recurring-a',
        ledgerId: 'ledger-a',
        updatedAt: updatedAt,
        payload: {
          'ledger_id': 'ledger-a',
          'protocol_version': 1,
          'time_zone': 'UTC',
          'tx_type': 'expense',
          'amount': '2',
          'currency_code': 'CNY',
          'frequency': 'monthly',
          'interval': 1,
          'start_date': deletedAt.toIso8601String(),
          'enabled': true,
          'updated_at': updatedAt.toIso8601String(),
        },
      ),
      _upsertEvent(
        changeId: '5',
        entityType: GetSyncPull200ResponseChangesInnerEntityTypeEnum
            .exchangeRateOverride,
        entityId: 'rate-a',
        updatedAt: updatedAt,
        payload: {
          'base_currency': 'CNY',
          'quote_currency': 'USD',
          'rate': '7.5',
          'updated_at': updatedAt.toIso8601String(),
        },
      ),
    ];
    when(() => api.getSyncPull(since: any(named: 'since'))).thenAnswer(
      (invocation) async => Response(
        requestOptions: RequestOptions(path: '/sync/pull'),
        statusCode: 200,
        data: GetSyncPull200Response(
          (builder) => builder
            ..changes = BuiltList<GetSyncPull200ResponseChangesInner>(
              changes,
            ).toBuilder()
            ..serverCursor = '5'
            ..hasMore = false,
        ),
      ),
    );

    await buildService(accountIdGetter: () => 'user-a').pull();

    final ledger = await (db.select(
      db.ledgers,
    )..where((row) => row.id.equals('ledger-a'))).getSingle();
    final category = await (db.select(
      db.categories,
    )..where((row) => row.id.equals('category-a'))).getSingle();
    final rate = await (db.select(
      db.exchangeRateOverrides,
    )..where((row) => row.id.equals('rate-a'))).getSingle();
    expect(ledger.scopeAccountId, 'user-a');
    expect(category.scopeAccountId, 'user-a');
    expect(rate.scopeAccountId, 'user-a');

    final deletedAtByEntity = <String, Future<DateTime?>>{
      'ledger': Future.value(ledger.deletedAt),
      'transaction':
          (db.select(db.transactions)
                ..where((row) => row.id.equals('transaction-a')))
              .getSingle()
              .then((row) => row.deletedAt),
      'category': Future.value(category.deletedAt),
      'recurring_transaction':
          (db.select(db.recurringTransactions)
                ..where((row) => row.id.equals('recurring-a')))
              .getSingle()
              .then((row) => row.deletedAt),
      'exchange_rate_override': Future.value(rate.deletedAt),
    };
    for (final entry in deletedAtByEntity.entries) {
      expect(
        await entry.value,
        isNull,
        reason: '${entry.key} 的远端 upsert 应清除本地 tombstone',
      );
    }
  });
}
