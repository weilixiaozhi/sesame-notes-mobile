import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' as d;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_api_client/sesame_api_client.dart';
import 'package:sesame_notes/data/db.dart';
import 'package:sesame_notes/data/repositories/local/memo_repository.dart';
import 'package:sesame_notes/sync/sync_service.dart';

const account = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
const normalBookId = '11111111-1111-4111-8111-111111111111';
const normalBinding = '22222222-2222-4222-8222-222222222222';
const normalEntryId = '33333333-3333-4333-8333-333333333333';
const secondEntryId = '44444444-4444-4444-8444-444444444444';
const credentialsBookId = '55555555-5555-4555-8555-555555555555';
const credentialsBinding = '66666666-6666-4666-8666-666666666666';
const credentialsEntryId = '77777777-7777-4777-8777-777777777777';
final instant = DateTime.utc(2026, 11, 1, 8);
final wireTime = instant.toIso8601String();

/// 记录真实上传字节，并按实体返回成功确认或注入网络错误。
class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);

  Future<Map<String, Object?>> Function(
    RequestOptions options,
    Map<String, dynamic>? body,
  )
  respond;

  /// 完整上传正文原文，用于验证重试始终重放同一冻结字节。
  final sentBodies = <String>[];

  /// 从上传正文解出的 change，用于按实体断言发送投影。
  final sentChanges = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    Map<String, dynamic>? body;
    if (options.data is String) {
      final raw = options.data as String;
      sentBodies.add(raw);
      body = jsonDecode(raw) as Map<String, dynamic>;
      sentChanges.addAll(
        (body['changes'] as List).cast<Map<String, dynamic>>(),
      );
    }
    final response = await respond(options, body);
    return ResponseBody.fromString(
      jsonEncode(response),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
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
  late _Adapter adapter;
  late SyncService sync;
  late bool stableIds;
  late bool normalOrder;

  SyncService buildSyncService() => SyncService(
    client: client,
    db: db,
    deviceId: 'device',
    memoRepository: MemoRepository(db),
    currentAccountIdGetter: () => account,
    supportsStableIds: () => stableIds,
    supportsMemoNormalOrder: () => normalOrder,
  );

  setUp(() {
    stableIds = true;
    normalOrder = false;
    db = SesameDatabase.withExecutor(NativeDatabase.memory());
    adapter = _Adapter((_, _) async => throw StateError('未配置响应'));
    client = SesameApiClient(basePathOverride: 'https://memo-order.test');
    client.dio.httpClientAdapter = adapter;
    sync = buildSyncService();
  });

  tearDown(() async {
    client.dio.close(force: true);
    await db.close();
  });

  Future<void> seedBook({
    required String id,
    required String type,
    required String binding,
  }) => db
      .into(db.memoBooks)
      .insert(
        MemoBooksCompanion.insert(
          id: id,
          name: type == 'normal' ? '笔记' : '卡片',
          type: type,
          storageMode: const d.Value('cloud'),
          scopeAccountId: const d.Value(account),
          syncId: d.Value(binding),
          serverRevision: const d.Value(1),
          fullCursor: const d.Value('10'),
          createdAt: instant,
          updatedAt: instant,
        ),
      );

  Future<void> seedEntry({
    required String id,
    required String bookId,
    required String type,
    required String title,
    int? orderKey,
    int revision = 1,
  }) => db
      .into(db.memoEntries)
      .insert(
        MemoEntriesCompanion.insert(
          id: id,
          memoBookId: bookId,
          bookType: type,
          title: title,
          bodyFormat: d.Value(type == 'normal' ? 'delta_v1' : 'fields_v1'),
          body: d.Value(jsonEncode(_bodyFor(type))),
          orderKey: d.Value(orderKey),
          serverRevision: d.Value(revision),
          createdAt: instant,
          updatedAt: instant,
        ),
      );

  /// 入队一条待推送的条目正文，与本地实体正文保持同一形状。
  Future<void> seedPendingEntry({
    required String id,
    required String bookId,
    required String type,
    required String title,
    required int? orderKey,
    required String mutationId,
    int baseRevision = 1,
  }) => db
      .into(db.syncChanges)
      .insert(
        SyncChangesCompanion.insert(
          entityType: 'memo_entry',
          entityId: id,
          memoBookId: d.Value(bookId),
          action: 'upsert',
          payload: jsonEncode(
            _entryPayloadForOutbox(
              type: type,
              title: title,
              orderKey: orderKey,
            ),
          ),
          updatedAt: instant,
          mutationId: mutationId,
          accountId: const d.Value(account),
          baseRevision: d.Value(baseRevision),
        ),
      );

  Map<String, Object?> pushResponse(
    Map<String, dynamic> body, {
    Map<String, String> bindingByEntity = const {},
  }) {
    final changes = (body['changes'] as List).cast<Map<String, dynamic>>();
    return {
      'server_cursor': '12',
      'outcomes': [
        for (final change in changes)
          {
            'mutation_id': change['mutation_id'],
            'entity_id': change['entity_id'],
            'status': 'accepted',
            'change_id': '12',
            'revision': (change['base_revision'] as int? ?? 0) + 1,
            'sync_id':
                bindingByEntity[change['entity_id'] as String] ?? normalBinding,
          },
      ],
    };
  }

  Map<String, dynamic> sentChange(String entityId) => adapter.sentChanges
      .lastWhere((change) => change['entity_id'] == entityId);

  group('memo_entry 顺序键推送能力门控', () {
    test('旧服务端发送投影剥离普通笔记 order_key，重试保持同一冻结字节', () async {
      await seedBook(id: normalBookId, type: 'normal', binding: normalBinding);
      await seedEntry(
        id: normalEntryId,
        bookId: normalBookId,
        type: 'normal',
        title: '本地笔记',
        orderKey: 5,
      );
      await seedPendingEntry(
        id: normalEntryId,
        bookId: normalBookId,
        type: 'normal',
        title: '本地笔记',
        orderKey: 5,
        mutationId: 'm-normal',
      );

      var attempts = 0;
      adapter.respond = (options, body) async {
        expect(options.method, 'POST');
        attempts++;
        // 首次上传模拟回执丢失：请求正文已生成但结果未知。
        if (attempts == 1) {
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
          );
        }
        return pushResponse(body!);
      };

      await expectLater(sync.push(), throwsA(isA<DioException>()));

      // 本地 outbox 正文保留真实顺序键；旧服务端只影响实际发送投影。
      final queuedNormal = await db.select(db.syncChanges).getSingle();
      expect(jsonDecode(queuedNormal.payload)['order_key'], '5');
      expect(queuedNormal.frozenRequest, isNotNull);
      final firstBody = adapter.sentBodies.single;

      await sync.push();

      final normal = sentChange(normalEntryId);
      expect(
        (normal['payload'] as Map)['order_key'],
        isNull,
        reason: '旧服务端不接受普通笔记非空 order_key',
      );
      expect((normal['payload'] as Map)['title'], '本地笔记');
      // 冻结请求只生成一次，重试必须重放同一字节而非重新构造投影。
      expect(adapter.sentBodies, hasLength(2));
      expect(adapter.sentBodies.last, firstBody);
      expect(
        await (db.select(
          db.syncChanges,
        )..where((c) => c.pushedAt.isNull())).get(),
        isEmpty,
      );
    });

    test('旧服务端 credentials 顺序键保持既有契约原样上报', () async {
      await seedBook(
        id: credentialsBookId,
        type: 'credentials',
        binding: credentialsBinding,
      );
      await seedEntry(
        id: credentialsEntryId,
        bookId: credentialsBookId,
        type: 'credentials',
        title: '本地卡片',
        orderKey: 0,
      );
      await seedPendingEntry(
        id: credentialsEntryId,
        bookId: credentialsBookId,
        type: 'credentials',
        title: '本地卡片',
        orderKey: 0,
        mutationId: 'm-credentials',
      );
      adapter.respond = (options, body) async => pushResponse(
        body!,
        bindingByEntity: {credentialsEntryId: credentialsBinding},
      );

      await sync.push();

      expect(
        (sentChange(credentialsEntryId)['payload'] as Map)['order_key'],
        '0',
        reason: 'credentials 顺序键不受普通笔记门控影响',
      );
    });

    test('服务端回显 level2 时普通笔记 order_key 原样上报', () async {
      normalOrder = true;
      await seedBook(id: normalBookId, type: 'normal', binding: normalBinding);
      await seedEntry(
        id: normalEntryId,
        bookId: normalBookId,
        type: 'normal',
        title: '本地笔记',
        orderKey: 5,
      );
      await seedPendingEntry(
        id: normalEntryId,
        bookId: normalBookId,
        type: 'normal',
        title: '本地笔记',
        orderKey: 5,
        mutationId: 'm-normal',
      );
      adapter.respond = (options, body) async => pushResponse(body!);

      await sync.push();

      expect((sentChange(normalEntryId)['payload'] as Map)['order_key'], '5');
    });

    test('已冻结请求按原字节重放，服务端降级也不重写冻结正文', () async {
      await seedBook(id: normalBookId, type: 'normal', binding: normalBinding);
      await seedEntry(
        id: normalEntryId,
        bookId: normalBookId,
        type: 'normal',
        title: '本地笔记',
        orderKey: 5,
      );
      // 模拟服务端仍回显 level2 时冻结的请求：正文包含真实普通笔记顺序键。
      final frozenPayload = _entryPayloadForOutbox(
        type: 'normal',
        title: '本地笔记',
        orderKey: 5,
      );
      final frozen = jsonEncode({
        'mutation_id': 'm-frozen',
        'entity_type': 'memo_entry',
        'entity_id': normalEntryId,
        'ledger_id': null,
        'day_book_id': null,
        'memo_book_id': normalBookId,
        'sync_id': normalBinding,
        'base_revision': 1,
        'action': 'upsert',
        'updated_at': wireTime,
        'payload': frozenPayload,
      });
      await db
          .into(db.syncChanges)
          .insert(
            SyncChangesCompanion.insert(
              entityType: 'memo_entry',
              entityId: normalEntryId,
              memoBookId: const d.Value(normalBookId),
              action: 'upsert',
              payload: jsonEncode(frozenPayload),
              updatedAt: instant,
              mutationId: 'm-frozen',
              accountId: const d.Value(account),
              baseRevision: const d.Value(1),
              frozenRequest: d.Value(frozen),
            ),
          );
      // 冻结后服务端回退到能力级别 1：已冻结请求仍是确认凭据，不能改写字节。
      normalOrder = false;
      adapter.respond = (options, body) async => pushResponse(body!);

      await sync.push();

      expect(
        (sentChange(normalEntryId)['payload'] as Map)['order_key'],
        '5',
        reason: '冻结请求用于确认，发送时不能按当前能力重新投影',
      );
      expect(adapter.sentBodies.single, contains('"order_key":"5"'));
    });
  });

  group('memo_entry 顺序键拉取能力门控', () {
    test('旧服务端增量回显 null 顺序时保留本地普通笔记顺序', () async {
      await seedBook(id: normalBookId, type: 'normal', binding: normalBinding);
      await seedBook(
        id: credentialsBookId,
        type: 'credentials',
        binding: credentialsBinding,
      );
      await seedEntry(
        id: normalEntryId,
        bookId: normalBookId,
        type: 'normal',
        title: '本地笔记',
        orderKey: 5,
      );
      await seedEntry(
        id: credentialsEntryId,
        bookId: credentialsBookId,
        type: 'credentials',
        title: '本地卡片',
        orderKey: 0,
      );
      await db
          .into(db.syncState)
          .insert(
            SyncStateCompanion.insert(
              deviceId: 'device',
              accountId: const d.Value(account),
              serverCursor: const d.Value('10'),
              dayEventsCursor: const d.Value('10'),
              memosCursor: const d.Value('10'),
            ),
          );
      adapter.respond = (options, body) async {
        expect(options.path, '/api/v1/sync/pull');
        return {
          'changes': [
            {
              'change_id': '11',
              'entity_type': 'memo_entry',
              'entity_id': normalEntryId,
              'memo_book_id': normalBookId,
              'ledger_id': null,
              'day_book_id': null,
              'action': 'upsert',
              'payload': _entryPayload(
                id: normalEntryId,
                bookId: normalBookId,
                type: 'normal',
                title: '远端修改',
                orderKey: null,
                revision: 2,
              ),
              'updated_at': wireTime,
              'mutation_id': 'remote-normal',
              'device_id': 'remote',
            },
            {
              'change_id': '11',
              'entity_type': 'memo_entry',
              'entity_id': credentialsEntryId,
              'memo_book_id': credentialsBookId,
              'ledger_id': null,
              'day_book_id': null,
              'action': 'upsert',
              'payload': _entryPayload(
                id: credentialsEntryId,
                bookId: credentialsBookId,
                type: 'credentials',
                title: '远端卡片',
                orderKey: 9,
                revision: 2,
              ),
              'updated_at': wireTime,
              'mutation_id': 'remote-credentials',
              'device_id': 'remote',
            },
          ],
          'server_cursor': '11',
          'has_more': false,
        };
      };

      await sync.pull();

      final normal = await (db.select(
        db.memoEntries,
      )..where((e) => e.id.equals(normalEntryId))).getSingle();
      expect(normal.title, '远端修改', reason: '远端版本仍须正常落库');
      expect(normal.orderKey, 5, reason: '旧服务端不保存顺序，不能清空本地顺序');
      expect(normal.serverRevision, 2);
      final credentials = await (db.select(
        db.memoEntries,
      )..where((e) => e.id.equals(credentialsEntryId))).getSingle();
      expect(
        credentials.orderKey,
        9,
        reason: 'credentials 顺序键沿用服务端值，不参与普通笔记门控',
      );
      expect(credentials.title, '远端卡片');
    });

    test('服务端回显 level2 时普通笔记以远端顺序为准', () async {
      normalOrder = true;
      await seedBook(id: normalBookId, type: 'normal', binding: normalBinding);
      await seedEntry(
        id: normalEntryId,
        bookId: normalBookId,
        type: 'normal',
        title: '本地笔记',
        orderKey: 5,
      );
      await seedEntry(
        id: secondEntryId,
        bookId: normalBookId,
        type: 'normal',
        title: '本地第二条',
        orderKey: 3,
      );
      adapter.respond = (options, body) async {
        expect(options.path, '/api/v1/sync/memo-books/full');
        return {
          'memo_book': _bookPayload(
            id: normalBookId,
            type: 'normal',
            binding: normalBinding,
          ),
          'memo_entries': [
            _entryPayload(
              id: normalEntryId,
              bookId: normalBookId,
              type: 'normal',
              title: '远端笔记',
              orderKey: 7,
              revision: 2,
            ),
            _entryPayload(
              id: secondEntryId,
              bookId: normalBookId,
              type: 'normal',
              title: '远端清空顺序',
              orderKey: null,
              revision: 2,
            ),
          ],
          'server_cursor': '10',
        };
      };

      await sync.fullMemoBook(memoBookId: normalBookId);

      final first = await (db.select(
        db.memoEntries,
      )..where((e) => e.id.equals(normalEntryId))).getSingle();
      expect(first.orderKey, 7, reason: 'level2 服务端顺序原样落库');
      expect(first.title, '远端笔记');
      final second = await (db.select(
        db.memoEntries,
      )..where((e) => e.id.equals(secondEntryId))).getSingle();
      expect(second.orderKey, isNull, reason: 'level2 以服务端显式 null 为准');
    });

    test('旧服务端全量回显 null 顺序时保留本地顺序，墓碑逻辑不变', () async {
      await seedBook(id: normalBookId, type: 'normal', binding: normalBinding);
      await seedEntry(
        id: normalEntryId,
        bookId: normalBookId,
        type: 'normal',
        title: '本地笔记',
        orderKey: 5,
      );
      await seedEntry(
        id: secondEntryId,
        bookId: normalBookId,
        type: 'normal',
        title: '远端已删除',
        orderKey: 2,
      );
      adapter.respond = (options, body) async => {
        'memo_book': _bookPayload(
          id: normalBookId,
          type: 'normal',
          binding: normalBinding,
        ),
        'memo_entries': [
          _entryPayload(
            id: normalEntryId,
            bookId: normalBookId,
            type: 'normal',
            title: '远端修改',
            orderKey: null,
            revision: 2,
          ),
        ],
        'server_cursor': '10',
      };

      await sync.fullMemoBook(memoBookId: normalBookId);

      final preserved = await (db.select(
        db.memoEntries,
      )..where((e) => e.id.equals(normalEntryId))).getSingle();
      expect(preserved.title, '远端修改');
      expect(preserved.orderKey, 5, reason: '旧服务端全量不能清空本地顺序');
      final tombstone = await (db.select(
        db.memoEntries,
      )..where((e) => e.id.equals(secondEntryId))).getSingle();
      expect(tombstone.deletedAt, isNotNull, reason: '快照缺失条目仍按墓碑删除');
      expect(tombstone.orderKey, 2, reason: '墓碑只更新版本与删除时间');
    });

    test('旧服务端冲突采用远端时保留本地普通笔记顺序', () async {
      await seedBook(id: normalBookId, type: 'normal', binding: normalBinding);
      await seedEntry(
        id: normalEntryId,
        bookId: normalBookId,
        type: 'normal',
        title: '本地笔记',
        orderKey: 5,
      );
      await seedPendingEntry(
        id: normalEntryId,
        bookId: normalBookId,
        type: 'normal',
        title: '本地修改',
        orderKey: 5,
        mutationId: 'm-local',
      );
      await db
          .into(db.syncState)
          .insert(
            SyncStateCompanion.insert(
              deviceId: 'device',
              accountId: const d.Value(account),
              serverCursor: const d.Value('10'),
              dayEventsCursor: const d.Value('10'),
              memosCursor: const d.Value('10'),
            ),
          );
      adapter.respond = (options, body) async {
        expect(options.path, '/api/v1/sync/pull');
        return {
          'changes': [
            {
              'change_id': '11',
              'entity_type': 'memo_entry',
              'entity_id': normalEntryId,
              'memo_book_id': normalBookId,
              'ledger_id': null,
              'day_book_id': null,
              'action': 'upsert',
              'payload': _entryPayload(
                id: normalEntryId,
                bookId: normalBookId,
                type: 'normal',
                title: '远端版本',
                orderKey: null,
                revision: 2,
              ),
              'updated_at': wireTime,
              'mutation_id': 'remote-version',
              'device_id': 'remote',
            },
          ],
          'server_cursor': '11',
          'has_more': false,
        };
      };

      await sync.pull();
      final conflict = await db.select(db.syncConflicts).getSingle();
      expect(conflict.status, 'OPEN');
      expect((await db.select(db.memoEntries).getSingle()).title, '本地笔记');

      await sync.resolveConflictAdoptRemote(conflict.id);

      final adopted = await db.select(db.memoEntries).getSingle();
      expect(adopted.title, '远端版本', reason: '采用远端后正文以远端为准');
      expect(adopted.serverRevision, 2);
      expect(adopted.orderKey, 5, reason: '冲突采用远端不能清空本地普通笔记顺序');
      expect(
        (await db.select(db.syncConflicts).getSingle()).status,
        'RESOLVED_REMOTE',
      );
    });
  });
}

Map<String, Object?> _bodyFor(String type) => type == 'normal'
    ? {
        'ops': [
          {'insert': '正文\n'},
        ],
      }
    : {
        'fields': [
          {'label': '账号', 'value': 'someone'},
        ],
      };

Map<String, Object?> _bookPayload({
  required String id,
  required String type,
  required String binding,
}) => {
  'id': id,
  'name': type == 'normal' ? '笔记' : '卡片',
  'type': type,
  'sync_id': binding,
  'revision': 1,
  'created_at': wireTime,
  'updated_at': wireTime,
  'deleted_at': null,
};

Map<String, Object?> _entryPayload({
  required String id,
  required String bookId,
  required String type,
  required String title,
  required int? orderKey,
  String? binding,
  int revision = 1,
}) => {
  'id': id,
  'memo_book_id': bookId,
  'book_type': type,
  'title': title,
  'body_format': type == 'normal' ? 'delta_v1' : 'fields_v1',
  'body': _bodyFor(type),
  'order_key': orderKey?.toString(),
  'created_at': wireTime,
  'updated_at': wireTime,
  'deleted_at': null,
  'sync_id':
      binding ??
      (bookId == credentialsBookId ? credentialsBinding : normalBinding),
  'revision': revision,
  'book_updated_at': wireTime,
};

/// 本地待推正文与推送 payload 同形：真实顺序键由发送投影决定是否上报。
Map<String, Object?> _entryPayloadForOutbox({
  required String type,
  required String title,
  required int? orderKey,
}) => {
  'book_type': type,
  'title': title,
  'body_format': type == 'normal' ? 'delta_v1' : 'fields_v1',
  'body': _bodyFor(type),
  'order_key': orderKey?.toString(),
  'created_at': wireTime,
  'updated_at': wireTime,
};
