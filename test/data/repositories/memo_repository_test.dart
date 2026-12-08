import 'dart:convert';
import 'package:drift/drift.dart' as d;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/data/db.dart';
import 'package:sesame_notes/data/models/memo.dart';
import 'package:sesame_notes/data/models/memo_delta.dart';
import 'package:sesame_notes/data/models/memo_fields.dart';
import 'package:sesame_notes/data/models/memo_json.dart';
import 'package:sesame_notes/data/repositories/local/memo_repository.dart';
import 'package:sesame_notes/sync/storage/change_recorder_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SesameDatabase db;
  late MemoRepository repo;
  String? account;
  var generation = 0;
  const a = '11111111-1111-4111-8111-111111111111';
  const b = '22222222-2222-4222-8222-222222222222';
  const e = '33333333-3333-4333-8333-333333333333';
  final time = DateTime.parse('2026-09-08T12:34:56.789Z');
  MemoEntry entry(String book, {String id = e, bool card = false}) => MemoEntry(
    id: id,
    memoBookId: book,
    bookType: card ? 'credentials' : 'normal',
    title: card ? '原始凭据' : '',
    createdAt: time,
    updatedAt: time,
    bodyJson: card
        ? encodeMemoFields(const [
            MemoField(label: '账号', value: ' \u0000用户 '),
            MemoField(label: '密码', value: ' \u0000🔑\n '),
          ])
        : jsonEncode({
            'ops': [
              {'insert': '正文😀\n\n'},
            ],
          }),
    // 卡片顺序由仓储在保存时分配；普通笔记显式传入时按值保存，空值表示历史数据。
    orderKey: null,
  );
  setUp(() {
    account = null;
    generation = 0;
    db = SesameDatabase.withExecutor(NativeDatabase.memory());
    repo = MemoRepository(
      db,
      accountIdGetter: () => account,
      generationGetter: () => generation,
      changeRecorder: ChangeRecorderImpl(db, accountIdGetter: () => account),
    );
  });
  tearDown(() => db.close());

  final invalidCardBodies = <String, Object>{
    '缺少字段列表': <String, Object>{},
    '字段列表类型错误': {'fields': 1},
    '正文存在未知字段': {'fields': <Object>[], 'extra': true},
    '字段名称为空白': {
      'fields': [
        {'label': '  ', 'value': 'value'},
      ],
    },
    '字段名称超过上限': {
      'fields': [
        {'label': '名' * (memoLabelLimit + 1), 'value': 'value'},
      ],
    },
    '字段取值超过上限': {
      'fields': [
        {'label': '字段', 'value': 'x' * (memoValueLimit + 1)},
      ],
    },
    '字段数量超过上限': {
      'fields': List.generate(
        memoFieldLimit + 1,
        (index) => {'label': '字段$index', 'value': 'value'},
      ),
    },
    '字段取值包含孤立代理项': {
      'fields': [
        {'label': '字段', 'value': String.fromCharCode(0xd800)},
      ],
    },
  };

  /// 可见标题只能满足整卡内容要求，不能跳过字段协议及长度校验。
  test('可见标题的账号卡片仍逐项校验 fields_v1 正文', () {
    for (final invalid in invalidCardBodies.entries) {
      final value = MemoEntry(
        id: e,
        memoBookId: a,
        bookType: memoBookTypeCredentials,
        title: '可见卡片名称',
        createdAt: time,
        updatedAt: time,
        bodyJson: jsonEncode(invalid.value),
      );
      expect(value.validate, throwsFormatException, reason: invalid.key);
    }
    expect(
      MemoEntry(
        id: e,
        memoBookId: a,
        bookType: memoBookTypeCredentials,
        title: '只有名称的有效卡片',
        createdAt: time,
        updatedAt: time,
        bodyJson: '{"fields":[]}',
      ).validate,
      returnsNormally,
    );
  });

  for (final storage in ['local', 'cloud']) {
    /// 写入校验失败必须保持父本、正文和同步意图原样，云本也不能排入非法载荷。
    test('$storage 可见标题和非法字段零写入、父本不变、队列不变', () async {
      account = storage == 'cloud' ? 'owner' : null;
      await repo.createBook(
        id: a,
        name: '账号密码本',
        type: memoBookTypeCredentials,
        storageMode: storage,
      );
      final target = await repo.target(a);
      final beforeBook = await db.select(db.memoBooks).getSingle();
      final beforeChanges = await db.select(db.syncChanges).get();
      for (final invalid in invalidCardBodies.entries) {
        final value = MemoEntry(
          id: e,
          memoBookId: a,
          bookType: memoBookTypeCredentials,
          title: '可见卡片名称',
          createdAt: time,
          updatedAt: time,
          bodyJson: jsonEncode(invalid.value),
        );
        await expectLater(
          repo.saveEntry(value, target),
          throwsFormatException,
          reason: invalid.key,
        );
        expect(await db.select(db.memoEntries).get(), isEmpty);
        expect(await db.select(db.memoBooks).getSingle(), beforeBook);
        expect(await db.select(db.syncChanges).get(), beforeChanges);
      }
    });
  }

  test('创建、数据库、JSON 导入和备份快照拒绝日记本类型', () async {
    await expectLater(
      repo.createBook(id: a, name: '本', type: 'diary'),
      throwsA(anything),
    );
    await repo.createBook(id: a, name: '本', type: 'normal');
    await expectLater(
      db.customStatement('UPDATE memo_books SET type=? WHERE id=?', [
        'diary',
        a,
      ]),
      throwsA(anything),
    );
    final document = await repo.exportJson(a);
    final json =
        jsonDecode(utf8.decode(document.encode())) as Map<String, dynamic>;
    (json['books'] as List).single['type'] = 'diary';
    expect(
      () => MemoJsonDocument.decode(utf8.encode(jsonEncode(json))),
      throwsFormatException,
    );
    expect(
      () => MemoJsonDocument.validateSnapshotBook(
        MemoBook(
          id: a,
          name: '本',
          type: 'diary',
          createdAt: time,
          updatedAt: time,
        ),
        [],
      ),
      throwsFormatException,
    );
  });

  for (final type in ['normal', 'credentials']) {
    test('$type 普通笔记按编辑时间、卡片按手动顺序，日历保持编辑时间排序', () async {
      await repo.createBook(id: a, name: '排序测试', type: type);
      final target = await repo.target(a);
      final base = DateTime(2001, 1, 1);
      final ids = [b, e, '44444444-4444-4444-8444-444444444444'];
      final values = [
        for (var index = 0; index < ids.length; index++)
          MemoEntry(
            id: ids[index],
            memoBookId: a,
            bookType: type,
            title: '记录$index',
            createdAt: base.add(Duration(hours: index)).toUtc(),
            updatedAt: base.add(Duration(hours: index == 1 ? 1 : 3)).toUtc(),
            bodyJson: type == 'credentials'
                ? encodeMemoFields(const [
                    MemoField(label: '账号', value: 'demo'),
                    MemoField(label: '密码', value: 'demo-password'),
                  ])
                : '{"ops":[{"insert":"正文\\n"}]}',
            orderKey: type == 'credentials' ? index : null,
          ),
      ];
      for (final value in values) {
        await repo.saveEntry(value, target, preserveTimes: true);
      }
      final expected = [ids[0], ids[2], ids[1]];
      final listExpected = type == 'credentials' ? ids : expected;
      expect((await repo.getEntries(a)).map((entry) => entry.id), listExpected);
      expect(
        (await repo.watchEntries(a, limit: 2).first).map((entry) => entry.id),
        listExpected.take(2),
      );
      expect(
        (await repo.watchEntries(a, date: base).first).map((entry) => entry.id),
        expected,
      );
      await repo.saveEntry(values[1], target);
      expect(
        (await repo.watchEntries(a).first).first.id,
        type == 'credentials' ? ids[0] : ids[1],
      );
      expect(
        (await repo.watchEntries(a, date: base).first).map((entry) => entry.id),
        [ids[0], ids[2]],
      );
      expect(
        (await repo.getEntry(ids[1], target))!.createdAt,
        values[1].createdAt,
      );
    });
  }

  for (final type in ['normal', 'credentials']) {
    test('$type 日历按最后编辑日期计数，编辑后跨日跨月迁移', () async {
      await repo.createBook(id: a, name: '月历', type: type);
      await repo.createBook(id: b, name: '其他本', type: type);
      final target = await repo.target(a);
      final start = DateTime(2026, 9);
      final end = DateTime(2026, 10);
      final dates = [
        start.subtract(const Duration(milliseconds: 1)),
        start,
        end.subtract(const Duration(milliseconds: 1)),
        end,
        ...List.generate(101, (i) => DateTime(2026, 9, 9, 12, i)),
      ];
      String id(int index) =>
          '00000000-0000-4000-8000-${index.toString().padLeft(12, '0')}';
      MemoEntry value(int index, DateTime date, String bookId) => MemoEntry(
        id: id(index),
        memoBookId: bookId,
        bookType: type,
        title: '内容',
        createdAt: DateTime.utc(2001),
        updatedAt: date.toUtc(),
        bodyJson: type == 'credentials'
            ? encodeMemoFields(const [
                MemoField(label: '账号', value: 'demo'),
                MemoField(label: '密码', value: 'password'),
              ])
            : '{"ops":[{"insert":"正文\\n"}]}',
      );
      for (var i = 0; i < dates.length; i++) {
        await repo.saveEntry(
          value(i, dates[i], a),
          target,
          preserveTimes: true,
        );
      }
      await repo.saveEntry(
        value(1000, DateTime(2026, 9, 15), b),
        await repo.target(b),
        preserveTimes: true,
      );
      final stream = repo.watchCalendarCounts(a, start: start, until: end);
      expect(await stream.first, {
        start: 1,
        DateTime(2026, 9, 9): 101,
        DateTime(2026, 9, 30): 1,
      });
      expect(
        await repo
            .watchCalendarCounts(a, start: end, until: DateTime(2026, 11))
            .first,
        {end: 1},
      );
      expect(
        await repo
            .watchCalendarCounts(
              a,
              start: DateTime(2026, 9, 9),
              until: DateTime(2026, 9, 10),
            )
            .first,
        {DateTime(2026, 9, 9): 101},
      );
      expect(
        await repo
            .watchCalendarCounts(
              a,
              start: DateTime(2001),
              until: DateTime(2001, 2),
            )
            .first,
        isEmpty,
      );
      expect(await repo.watchEntries(a, date: DateTime(2001)).first, isEmpty);
      final removed = stream.firstWhere((counts) => !counts.containsKey(start));
      await repo.deleteEntry(id(1), target);
      expect(await removed, {
        DateTime(2026, 9, 9): 101,
        DateTime(2026, 9, 30): 1,
      });
      final added = stream.firstWhere(
        (counts) => counts.containsKey(DateTime(2026, 9, 20)),
      );
      await repo.saveEntry(
        value(2000, DateTime(2026, 9, 20), a),
        target,
        preserveTimes: true,
      );
      expect(await added, {
        DateTime(2026, 9, 9): 101,
        DateTime(2026, 9, 20): 1,
        DateTime(2026, 9, 30): 1,
      });
      final moved = stream.firstWhere(
        (counts) => !counts.containsKey(DateTime(2026, 9, 30)),
      );
      final nextDay = DateTime(2026, 10, 2);
      await repo.saveEntry(value(2, nextDay, a), target, preserveTimes: true);
      expect(await moved, {
        DateTime(2026, 9, 9): 101,
        DateTime(2026, 9, 20): 1,
      });
      expect(
        await repo.watchEntries(a, date: DateTime(2026, 9, 30)).first,
        isEmpty,
      );
      expect(
        (await repo.watchEntries(a, date: nextDay).first).single.id,
        id(2),
      );
      expect(
        await repo
            .watchCalendarCounts(a, start: end, until: DateTime(2026, 11))
            .first,
        {end: 1, nextDay: 1},
      );
      for (final date in (await stream.first).keys) {
        expect(await repo.watchEntries(a, date: date).first, isNotEmpty);
      }
      await (db.update(db.memoBooks)..where((book) => book.id.equals(a))).write(
        const MemoBooksCompanion(isHidden: d.Value(true)),
      );
      expect(await stream.first, isEmpty);
    });
  }

  test('云备忘录日历计数按账号隔离', () async {
    account = 'account-a';
    await repo.createBook(
      id: a,
      name: '云本',
      type: 'normal',
      storageMode: 'cloud',
    );
    await repo.saveEntry(entry(a), await repo.target(a), preserveTimes: true);
    final localTime = time.toLocal();
    final date = DateTime(localTime.year, localTime.month, localTime.day);
    final start = DateTime(localTime.year, localTime.month);
    final until = DateTime(localTime.year, localTime.month + 1);
    expect(
      await repo
          .watchCalendarCounts(
            a,
            start: start,
            until: until,
            accountId: account,
          )
          .first,
      {date: 1},
    );
    account = 'account-b';
    expect(
      await repo
          .watchCalendarCounts(
            a,
            start: start,
            until: until,
            accountId: account,
          )
          .first,
      isEmpty,
    );
    expect(
      await repo.watchCalendarCounts(a, start: start, until: until).first,
      isEmpty,
    );
  });

  test('JSON 单本原值往返、收据不复活删除条目与身份冲突', () async {
    await repo.createBook(id: a, name: '密码', type: 'credentials');
    await repo.createBook(id: b, name: '目标', type: 'credentials');
    await repo.saveEntry(
      entry(a, card: true),
      await repo.target(a),
      preserveTimes: true,
    );
    final file = MemoJsonDocument.decode((await repo.exportJson(a)).encode());
    const x = b;
    final target = await repo.target(x);
    final result = await repo.importJson(
      await repo.previewImport(file, target),
    );
    expect(result.imported, 1);
    final saved = (await repo.getEntries(x)).single;
    expect(saved.fields.map((field) => field.label).toList(), ['账号', '密码']);
    expect(saved.fields[0].value, ' \u0000用户 ');
    expect(saved.fields[1].value, ' \u0000🔑\n ');
    expect(saved.createdAt, time);
    await repo.deleteEntry(saved.id, await repo.target(x));
    final again = await repo.importJson(await repo.previewImport(file, target));
    expect(again.skipped, 1);
    expect(await repo.getEntries(x), isEmpty);
    expect((await repo.getBooks()).length, 2);
    final changed =
        jsonDecode(utf8.decode(file.encode())) as Map<String, dynamic>;
    // 正文变化后同一来源条目指纹不同，必须判为身份冲突而不能覆盖。
    changed['books'][0]['entries'][0]['body'] = {
      'fields': [
        {'label': '账号', 'value': 'different'},
      ],
    };
    final invalid = MemoJsonDocument.decode(utf8.encode(jsonEncode(changed)));
    await expectLater(
      repo.importJson(await repo.previewImport(invalid, target)),
      throwsStateError,
    );
    expect(await repo.getEntries(x), isEmpty);
  });

  test('保存与读取原样保留卡片字段 ID，旧条目无 ID 仍可读取', () async {
    await repo.createBook(id: a, name: '密码', type: 'credentials');
    const fieldId = '9f8e7d6c-5b4a-4392-8171-60514f3e2d1c';
    await repo.saveEntry(
      MemoEntry(
        id: e,
        memoBookId: a,
        bookType: 'credentials',
        title: '带 ID 的卡片',
        bodyJson: encodeMemoFields(const [
          MemoField(label: '账号', value: 'alice', id: fieldId),
          MemoField(label: '密码', value: 'secret'),
        ]),
        createdAt: time,
        updatedAt: time,
      ),
      await repo.target(a),
    );
    final saved = await repo.getEntry(e, await repo.target(a));
    expect(saved!.fields.map((field) => field.id), [fieldId, null]);
    expect(saved.fields.map((field) => field.label), ['账号', '密码']);
  });

  // 未知字段不参与导入，已声明字段照常校验；重复键和深层嵌套等歧义仍然拒绝。
  test('JSON 未知字段被忽略，已声明字段照常导入', () async {
    await repo.createBook(id: a, name: '密码', type: 'credentials');
    await repo.createBook(id: b, name: '目标', type: 'credentials');
    await repo.saveEntry(
      entry(a, card: true),
      await repo.target(a),
      preserveTimes: true,
    );
    final raw =
        jsonDecode(utf8.decode((await repo.exportJson(a)).encode()))
            as Map<String, dynamic>;
    raw['future_header'] = 'v2';
    final book = (raw['books'] as List).first as Map<String, dynamic>;
    book['future_book_field'] = true;
    (book['entries'] as List).first['future_entry_field'] = 7;

    final file = MemoJsonDocument.decode(utf8.encode(jsonEncode(raw)));
    final result = await repo.importJson(
      await repo.previewImport(file, await repo.target(b)),
    );

    expect(result.imported, 1);
    final saved = (await repo.getEntries(b)).single;
    expect(saved.fields.map((field) => field.label).toList(), ['账号', '密码']);
    expect(saved.fields[0].value, ' \u0000用户 ');
    expect(saved.fields[1].value, ' \u0000🔑\n ');
    expect(saved.createdAt, time);
  });

  test('JSON 重复键、深层结构、关系错误拒绝；预览后变化与换号零写入', () async {
    expect(
      () =>
          MemoJsonDocument.decode(utf8.encode('{"format":1,"for\\u006dat":2}')),
      throwsFormatException,
    );
    expect(
      () => MemoJsonDocument.decode(utf8.encode('${'[' * 33}${']' * 33}')),
      throwsFormatException,
    );
    await repo.createBook(id: a, name: '原本', type: 'normal');
    await repo.createBook(id: b, name: '目标', type: 'normal');
    await repo.saveEntry(entry(a), await repo.target(a));
    final file = await repo.exportJson(a);
    final target = await repo.target(b);
    var preview = await repo.previewImport(file, target);
    await repo.renameBook(await repo.target(b), '变化');
    await expectLater(repo.importJson(preview), throwsStateError);
    expect(await repo.getEntries(b), isEmpty);
    preview = await repo.previewImport(file, target);
    generation++;
    await expectLater(repo.importJson(preview), throwsStateError);
    expect(await repo.getEntries(b), isEmpty);
  });

  test('普通笔记导入按文件顺序形成置顶块，既有条目相对顺序不变', () async {
    await repo.createBook(id: a, name: '目标', type: 'normal');
    final target = await repo.target(a);
    final existing = [b, e];
    for (final (index, id) in existing.indexed) {
      await repo.saveEntry(
        MemoEntry(
          id: id,
          memoBookId: a,
          bookType: 'normal',
          title: '原有$index',
          createdAt: time,
          updatedAt: time,
          bodyJson: '{"ops":[{"insert":"正文\\n"}]}',
        ),
        target,
      );
    }
    expect((await repo.getEntries(a)).map((entry) => entry.title), [
      '原有1',
      '原有0',
    ]);
    const sourceBookId = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
    const exportId = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
    final sourceIds = [
      'cccccccc-cccc-4ccc-8ccc-cccccccccccc',
      'dddddddd-dddd-4ddd-8ddd-dddddddddddd',
      'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee',
    ];
    final sourceBook = MemoBook(
      id: sourceBookId,
      name: '来源',
      type: 'normal',
      createdAt: time,
      updatedAt: time,
    );
    final document = MemoJsonDocument(exportId, time, [
      MemoJsonBook(sourceBook, [
        for (final (index, id) in sourceIds.indexed)
          MemoEntry(
            id: id,
            memoBookId: sourceBookId,
            bookType: 'normal',
            title: '导入$index',
            createdAt: time,
            updatedAt: time,
            bodyJson: '{"ops":[{"insert":"正文\\n"}]}',
          ),
      ]),
    ]);
    final preview = await repo.previewImport(document, target);
    final result = await repo.importJson(preview);
    expect(result.imported, 3);
    final entries = await repo.getEntries(a);
    expect(entries.map((entry) => entry.title), [
      '导入0',
      '导入1',
      '导入2',
      '原有1',
      '原有0',
    ]);
    // 导入块连续占用最大键之上的位置，既有条目键值不变。
    expect(entries.map((entry) => entry.orderKey), [4, 3, 2, 1, 0]);
    // 重复导入由收据去重，不改动顺序与内容。
    final again = await repo.importJson(
      await repo.previewImport(document, target),
    );
    expect(again.skipped, 3);
    expect((await repo.getEntries(a)).map((entry) => entry.title), [
      '导入0',
      '导入1',
      '导入2',
      '原有1',
      '原有0',
    ]);
  });

  test('多本文件拒绝；单本导入中途失败时内容、回执及云队列全部回滚', () async {
    account = 'owner';
    await repo.createBook(id: a, name: '来源', type: 'normal');
    await repo.createBook(
      id: b,
      name: '目标',
      type: 'normal',
      storageMode: 'cloud',
    );
    await repo.saveEntry(entry(a), await repo.target(a));
    await repo.saveEntry(
      entry(a, id: '44444444-4444-4444-8444-444444444444'),
      await repo.target(a),
    );
    final file = await repo.exportJson(a);
    final multiple = {
      ...file.json,
      'books': [
        ...file.books.map((book) => book.json),
        ...file.books.map((book) => book.json),
      ],
    };
    expect(
      () => MemoJsonDocument.decode(utf8.encode(jsonEncode(multiple))),
      throwsFormatException,
    );
    final preview = await repo.previewImport(file, await repo.target(b));
    final pending = await db.select(db.syncChanges).get();
    await db.customStatement(
      "CREATE TRIGGER memo_import_failure BEFORE INSERT ON memo_entries WHEN NEW.memo_book_id = '$b' AND EXISTS (SELECT 1 FROM memo_entries WHERE memo_book_id = '$b') BEGIN SELECT RAISE(ABORT, 'injected'); END",
    );
    await expectLater(repo.importJson(preview), throwsA(anything));
    expect(await repo.getEntries(b, accountId: account), isEmpty);
    expect(await db.select(db.memoImportReceipts).get(), isEmpty);
    expect(await db.select(db.syncChanges).get(), pending);
    expect((await repo.getEntries(a)).length, 2);
  });

  test('毫秒时间、正文空白与原始凭据无损保存，卡片墓碑不占活动顺序', () async {
    await repo.createBook(id: a, name: '同名', type: 'normal');
    await repo.createBook(id: b, name: '同名', type: 'credentials');
    final noteTarget = await repo.target(a), cardTarget = await repo.target(b);
    await repo.saveEntry(entry(a), noteTarget, preserveTimes: true);
    final note = (await repo.getEntries(a)).single;
    expect(note.createdAt, time);
    expect(note.bodyJson, entry(a).bodyJson);
    // 普通笔记：正文必须是 delta，顺序键必须为空。
    expect(note.orderKey, isNull);
    expect(
      () => validateMemoDelta(jsonDecode(note.bodyJson!)),
      returnsNormally,
    );
    await repo.saveEntry(
      entry(b, id: a, card: true),
      cardTarget,
      preserveTimes: true,
    );
    final card = (await repo.getEntries(b)).single;
    expect(card.fields.map((field) => field.label).toList(), ['账号', '密码']);
    expect(card.fields[0].value, ' \u0000用户 ');
    expect(card.fields[1].value, ' \u0000🔑\n ');
    expect(card.orderKey, 0);
    await repo.deleteEntry(a, cardTarget);
    await repo.saveEntry(entry(b, id: b, card: true), cardTarget);
    expect((await repo.getEntries(b)).single.orderKey, 0);
    final deleted = await (db.select(
      db.memoEntries,
    )..where((entry) => entry.id.equals(a))).getSingle();
    expect(deleted.deletedAt, isNotNull);
    expect(deleted.body, card.bodyJson);
    expect((await repo.getBook(b))!.entryCount, 1);
    expect(await db.select(db.syncChanges).get(), isEmpty);
  });

  test('新卡片置顶：后续卡片顺序键整体后移，列表按手动顺序展示', () async {
    await repo.createBook(id: a, name: '账号本', type: 'credentials');
    final target = await repo.target(a);
    Future<void> addCard(String id, String title) => repo.saveEntry(
      MemoEntry(
        id: id,
        memoBookId: a,
        bookType: 'credentials',
        title: title,
        createdAt: time,
        updatedAt: time,
        bodyJson: encodeMemoFields([MemoField(label: '账号', value: title)]),
      ),
      target,
    );
    await addCard('44444444-4444-4444-8444-444444444444', '第一张');
    await addCard('55555555-5555-4555-8555-555555555555', '第二张');
    await addCard('66666666-6666-4666-8666-666666666666', '第三张');
    final entries = await repo.watchCredentialEntries(bookId: a).first;
    expect(entries.map((entry) => entry.title), ['第三张', '第二张', '第一张']);
    expect(entries.map((entry) => entry.orderKey), [0, 1, 2]);
  });

  test('父本过滤、不可变父子身份、同账号重新登录均守住固定目标', () async {
    account = 'owner';
    await repo.createBook(
      id: a,
      name: '云本',
      type: 'normal',
      storageMode: 'cloud',
    );
    final target = await repo.target(a);
    await repo.saveEntry(entry(a), target);
    final changes = await db.select(db.syncChanges).get();
    expect(changes.map((c) => c.entityType), ['memo_book', 'memo_entry']);
    expect(
      changes.every((c) => c.memoBookId == a && c.accountId == 'owner'),
      isTrue,
    );
    expect(await repo.getBooks(accountId: 'stranger'), isEmpty);
    expect(await repo.getEntries(a, accountId: 'stranger'), isEmpty);
    generation++;
    await expectLater(repo.saveEntry(entry(a), target), throwsStateError);
    account = 'stranger';
    await expectLater(repo.target(a), throwsStateError);
    await expectLater(
      db.customStatement('UPDATE memo_books SET type=? WHERE id=?', [
        'credentials',
        a,
      ]),
      throwsA(anything),
    );
    await expectLater(
      db.customStatement('UPDATE memo_entries SET memo_book_id=? WHERE id=?', [
        b,
        e,
      ]),
      throwsA(anything),
    );
    expect(await db.select(db.syncChanges).get(), hasLength(2));
  });
  test('日期按本地午夜区间查询且列表不加载正文，删除预览变化拒绝执行', () async {
    await repo.createBook(id: a, name: '本', type: 'normal');
    final target = await repo.target(a);
    await repo.saveEntry(entry(a), target, preserveTimes: true);
    final rows = await repo.watchEntries(a, date: time.toLocal()).first;
    expect(rows.single.id, e);
    expect(rows.single.bodyJson, isNull);
    expect(rows.single.orderKey, isNull, reason: '普通笔记不带顺序键');
    expect(rows.single.previewText, '正文😀\n\n');
    await expectLater(
      repo.deleteBook(target, expectedCount: 0),
      throwsStateError,
    );
    await repo.deleteBook(target, expectedCount: 1);
    expect(await db.select(db.memoEntries).get(), isEmpty);
  });
  test('数据库约束拒绝形状错误，保存失败不触及父本或产生队列', () async {
    await repo.createBook(id: a, name: '本', type: 'normal', createdAt: time);
    final target = await repo.target(a);
    await expectLater(
      repo.saveEntry(entry(a, card: true), target),
      throwsStateError,
    );
    // 卡片形状挂在普通本下：父子类型外键必须拒绝。
    await expectLater(
      db
          .into(db.memoEntries)
          .insert(
            MemoEntriesCompanion.insert(
              id: e,
              memoBookId: a,
              bookType: 'credentials',
              title: '错挂',
              bodyFormat: const d.Value('fields_v1'),
              body: d.Value(
                encodeMemoFields(const [MemoField(label: '账号', value: 'x')]),
              ),
              orderKey: const d.Value(0),
              createdAt: time,
              updatedAt: time,
            ),
          ),
      throwsA(anything),
    );
    // 普通笔记允许空顺序键和非负手动顺序，负值仍被正文约束拒绝。
    await db
        .into(db.memoEntries)
        .insert(
          MemoEntriesCompanion.insert(
            id: e,
            memoBookId: a,
            bookType: 'normal',
            title: '普通笔记',
            bodyFormat: const d.Value('delta_v1'),
            body: const d.Value('{"ops":[{"insert":"正文\\n"}]}'),
            orderKey: const d.Value(0),
            createdAt: time,
            updatedAt: time,
          ),
        );
    await expectLater(
      db
          .into(db.memoEntries)
          .insert(
            MemoEntriesCompanion.insert(
              id: '44444444-4444-4444-8444-444444444444',
              memoBookId: a,
              bookType: 'normal',
              title: '负顺序',
              bodyFormat: const d.Value('delta_v1'),
              body: const d.Value('{"ops":[{"insert":"正文\\n"}]}'),
              orderKey: const d.Value(-1),
              createdAt: time,
              updatedAt: time,
            ),
          ),
      throwsA(anything),
    );
    expect((await repo.getBook(a))!.updatedAt, time);
    expect(await db.select(db.memoEntries).get(), hasLength(1));
  });

  test('新建普通笔记置顶：分配活动最大顺序键+1，编辑不改变手动顺序', () async {
    await repo.createBook(id: a, name: '本', type: 'normal');
    final target = await repo.target(a);
    final ids = [b, e, '44444444-4444-4444-8444-444444444444'];
    MemoEntry note(String id, String title) => MemoEntry(
      id: id,
      memoBookId: a,
      bookType: 'normal',
      title: title,
      createdAt: time,
      updatedAt: time,
      bodyJson: '{"ops":[{"insert":"正文\\n"}]}',
    );
    for (var index = 0; index < ids.length; index++) {
      await repo.saveEntry(note(ids[index], '记录$index'), target);
    }
    final entries = await repo.getEntries(a);
    expect(entries.map((entry) => entry.id), [ids[2], ids[1], ids[0]]);
    expect(entries.map((entry) => entry.orderKey), [2, 1, 0]);
    expect((await repo.watchEntries(a).first).map((entry) => entry.id), [
      ids[2],
      ids[1],
      ids[0],
    ]);
    // 编辑旧笔记只更新时间，不改变手动顺序。
    await repo.saveEntry(note(ids[0], '记录0-修改'), target);
    expect((await repo.getEntries(a)).map((entry) => entry.id), [
      ids[2],
      ids[1],
      ids[0],
    ]);
    expect((await repo.getEntries(a)).last.title, '记录0-修改');
  });

  test('普通笔记历史空顺序键排在最后，重排后写入连续降序实值', () async {
    await repo.createBook(id: a, name: '本', type: 'normal');
    final target = await repo.target(a);
    final ids = [
      b,
      e,
      '44444444-4444-4444-8444-444444444444',
      '55555555-5555-4555-8555-555555555555',
    ];
    // 两条历史空键（按编辑时间回退）和两条实键，覆盖混合状态排序。
    final base = DateTime(2001, 1, 1);
    for (final (index, (id, order)) in [
      (ids[0], null),
      (ids[1], null),
      (ids[2], 5),
      (ids[3], 2),
    ].indexed) {
      final updated = base.add(Duration(hours: index));
      await repo.saveEntry(
        MemoEntry(
          id: id,
          memoBookId: a,
          bookType: 'normal',
          title: '记录$index',
          createdAt: updated,
          updatedAt: updated,
          bodyJson: '{"ops":[{"insert":"正文\\n"}]}',
          orderKey: order,
        ),
        target,
        preserveTimes: true,
      );
    }
    final before = await repo.getEntries(a);
    expect(before.map((entry) => entry.id), [ids[2], ids[3], ids[1], ids[0]]);
    expect((await repo.getEntriesByIds(ids, target)).map((entry) => entry.id), [
      ids[2],
      ids[3],
      ids[1],
      ids[0],
    ], reason: '批量读取与列表查询顺序一致');
    await repo.reorderEntries(target, before, [ids[0], ids[2], ids[1], ids[3]]);
    final after = await repo.getEntries(a);
    expect(after.map((entry) => entry.id), [ids[0], ids[2], ids[1], ids[3]]);
    expect(after.map((entry) => entry.orderKey), [3, 2, 1, 0]);
  });

  test('普通笔记可见子集重排只替换可见位置，隐藏条目相对顺序不变', () async {
    await repo.createBook(id: a, name: '本', type: 'normal');
    final target = await repo.target(a);
    final ids = [
      b,
      e,
      '44444444-4444-4444-8444-444444444444',
      '55555555-5555-4555-8555-555555555555',
    ];
    for (final (index, id) in ids.indexed) {
      await repo.saveEntry(
        MemoEntry(
          id: id,
          memoBookId: a,
          bookType: 'normal',
          title: '记录$index',
          createdAt: time,
          updatedAt: time,
          bodyJson: '{"ops":[{"insert":"正文\\n"}]}',
        ),
        target,
      );
    }
    final visible = (await repo.getEntries(a)).take(3).toList();
    await repo.reorderEntries(target, visible, [
      visible[1].id,
      visible[2].id,
      visible[0].id,
    ]);
    final entries = await repo.getEntries(a);
    // 可见位置被重新排列，隐藏的第四条仍在末尾，全量规范化成连续降序键。
    expect(entries.map((entry) => entry.id), [
      visible[1].id,
      visible[2].id,
      visible[0].id,
      ids[0],
    ]);
    expect(entries.map((entry) => entry.orderKey), [3, 2, 1, 0]);
    // 过期快照不能覆盖新顺序。
    await expectLater(
      repo.reorderEntries(target, visible, [
        visible[0].id,
        visible[1].id,
        visible[2].id,
      ]),
      throwsStateError,
    );
  });

  test('卡片重排使用通用入口，顺序键规范化为从 0 升序', () async {
    await repo.createBook(id: a, name: '账号本', type: 'credentials');
    final target = await repo.target(a);
    final ids = [b, e, '44444444-4444-4444-8444-444444444444'];
    for (final (index, id) in ids.indexed) {
      await repo.saveEntry(
        MemoEntry(
          id: id,
          memoBookId: a,
          bookType: 'credentials',
          title: '卡片$index',
          createdAt: time,
          updatedAt: time,
          bodyJson: encodeMemoFields([
            MemoField(label: '账号', value: 'demo$index'),
          ]),
          orderKey: index,
        ),
        target,
        preserveTimes: true,
      );
    }
    final visible = await repo.getEntries(a);
    await repo.reorderEntries(target, visible, [
      visible[2].id,
      visible[0].id,
      visible[1].id,
    ]);
    final entries = await repo.getEntries(a);
    expect(entries.map((entry) => entry.id), [
      visible[2].id,
      visible[0].id,
      visible[1].id,
    ]);
    expect(entries.map((entry) => entry.orderKey), [0, 1, 2]);
  });

  test('普通笔记顺序键达到上限时新建拒绝并保留原数据', () async {
    await repo.createBook(id: a, name: '本', type: 'normal');
    final target = await repo.target(a);
    await db
        .into(db.memoEntries)
        .insert(
          MemoEntriesCompanion.insert(
            id: e,
            memoBookId: a,
            bookType: 'normal',
            title: '上限',
            bodyFormat: const d.Value('delta_v1'),
            body: const d.Value('{"ops":[{"insert":"正文\\n"}]}'),
            orderKey: const d.Value(9223372036854775807),
            createdAt: time,
            updatedAt: time,
          ),
        );
    await expectLater(
      repo.saveEntry(
        MemoEntry(
          id: b,
          memoBookId: a,
          bookType: 'normal',
          title: '新笔记',
          createdAt: time,
          updatedAt: time,
          bodyJson: '{"ops":[{"insert":"正文\\n"}]}',
        ),
        target,
      ),
      throwsStateError,
    );
    expect((await repo.getEntries(a)).single.id, e);
  });
}
