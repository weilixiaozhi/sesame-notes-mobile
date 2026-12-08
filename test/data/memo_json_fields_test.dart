import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/data/models/memo.dart';
import 'package:sesame_notes/data/models/memo_json.dart';

const _bookId = '11111111-1111-4111-8111-111111111111';
const _entryId = '22222222-2222-4222-8222-222222222222';
const _exportId = '33333333-3333-4333-8333-333333333333';
const _fieldId = '44444444-4444-4444-8444-444444444444';
const _timeText = '2026-01-01T00:00:00.000Z';
final _time = DateTime.parse(_timeText);

MemoBook _book() => MemoBook(
  id: _bookId,
  name: '账号',
  type: 'credentials',
  createdAt: _time,
  updatedAt: _time,
);

MemoEntry _entry(Object? body) => MemoEntry(
  id: _entryId,
  memoBookId: _bookId,
  bookType: 'credentials',
  title: '卡片',
  bodyJson: jsonEncode(body),
  orderKey: 0,
  createdAt: _time,
  updatedAt: _time,
);

/// 与真实交换文件同形状的原始 JSON，用于验证解码兼容性。
Map<String, Object?> _documentJson(Object? body) => {
  'format': 'sesame-memos',
  'schema_version': 2,
  'export_id': _exportId,
  'exported_at': _timeText,
  'books': [
    {
      'source_book_id': _bookId,
      'name': '账号',
      'type': 'credentials',
      'created_at': _timeText,
      'updated_at': _timeText,
      'entries': [
        {
          'source_entry_id': _entryId,
          'source_book_id': _bookId,
          'book_type': 'credentials',
          'title': '卡片',
          'body_format': 'fields_v1',
          'body': body,
          'order_key': '0',
          'created_at': _timeText,
          'updated_at': _timeText,
        },
      ],
    },
  ],
};

void main() {
  test('交换文件导出去掉字段 ID，旧客户端可以解码', () {
    final document = MemoJsonDocument(_exportId, _time, [
      MemoJsonBook(_book(), [
        _entry({
          'fields': [
            {'label': '账号', 'value': 'alice', 'id': _fieldId},
          ],
        }),
      ]),
    ]);
    final raw =
        jsonDecode(utf8.decode(document.encode())) as Map<String, dynamic>;
    final entry = ((raw['books'] as List).first as Map)['entries'].first as Map;
    expect(entry['body'], {
      'fields': [
        {'label': '账号', 'value': 'alice'},
      ],
    });
    final decoded = MemoJsonDocument.decode(document.encode());
    expect(decoded.books.single.entries.single.fields.single.id, isNull);
  });

  test('导入旧 v2 fields JSON（无字段 ID）合法', () {
    final decoded = MemoJsonDocument.decode(
      utf8.encode(
        jsonEncode(
          _documentJson({
            'fields': [
              {'label': '账号', 'value': 'alice'},
              {'label': '密码', 'value': 'secret'},
            ],
          }),
        ),
      ),
    );
    final fields = decoded.books.single.entries.single.fields;
    expect(fields.map((field) => field.label), ['账号', '密码']);
    expect(fields.map((field) => field.id), [null, null]);
  });

  test('导入带字段 ID 的 v2 JSON 时保留 ID', () {
    final decoded = MemoJsonDocument.decode(
      utf8.encode(
        jsonEncode(
          _documentJson({
            'fields': [
              {'label': '账号', 'value': 'alice', 'id': _fieldId},
            ],
          }),
        ),
      ),
    );
    expect(decoded.books.single.entries.single.fields.single.id, _fieldId);
  });

  test('导入非法字段 ID 被拒绝', () {
    expect(
      () => MemoJsonDocument.decode(
        utf8.encode(
          jsonEncode(
            _documentJson({
              'fields': [
                {'label': '账号', 'value': 'alice', 'id': 'not-a-uuid'},
              ],
            }),
          ),
        ),
      ),
      throwsFormatException,
    );
  });

  test('普通笔记导出顺序键固定为空，解码保持文件数组顺序', () {
    final document = MemoJsonDocument(_exportId, _time, [
      MemoJsonBook(
        MemoBook(
          id: _bookId,
          name: '笔记',
          type: 'normal',
          createdAt: _time,
          updatedAt: _time,
        ),
        [
          for (final (index, title) in ['最新', '中间', '最早'].indexed)
            MemoEntry(
              id: '2222222$index-2222-4222-8222-222222222222',
              memoBookId: _bookId,
              bookType: 'normal',
              title: title,
              bodyJson: '{"ops":[{"insert":"正文\\n"}]}',
              orderKey: 2 - index,
              createdAt: _time,
              updatedAt: _time,
            ),
        ],
      ),
    ]);
    final raw =
        jsonDecode(utf8.decode(document.encode())) as Map<String, dynamic>;
    final entries = (raw['books'] as List).single['entries'] as List;
    expect(entries.map((entry) => entry['order_key']), [null, null, null]);
    final decoded = MemoJsonDocument.decode(document.encode());
    expect(decoded.books.single.entries.map((entry) => entry.title), [
      '最新',
      '中间',
      '最早',
    ], reason: '空顺序键时 entries 数组顺序就是唯一顺序信号');
  });

  test('普通笔记导入接受非负 int64 顺序键并按降序排列', () {
    Map<String, Object?> normalDocument(List<Map<String, Object?>> entries) => {
      'format': 'sesame-memos',
      'schema_version': 2,
      'export_id': _exportId,
      'exported_at': _timeText,
      'books': [
        {
          'source_book_id': _bookId,
          'name': '笔记',
          'type': 'normal',
          'created_at': _timeText,
          'updated_at': _timeText,
          'entries': entries,
        },
      ],
    };
    Map<String, Object?> entry(String id, Object? orderKey) => {
      'source_entry_id': id,
      'source_book_id': _bookId,
      'book_type': 'normal',
      'title': '标题-$id',
      'body_format': 'delta_v1',
      'body': {
        'ops': [
          {'insert': '正文\n'},
        ],
      },
      'order_key': orderKey,
      'created_at': _timeText,
      'updated_at': _timeText,
    };

    final decoded = MemoJsonDocument.decode(
      utf8.encode(
        jsonEncode(
          normalDocument([
            entry('11111111-1111-4111-8111-111111111111', '0'),
            entry('22222222-2222-4222-8222-222222222222', '7'),
            entry('33333333-3333-4333-8333-333333333333', '3'),
          ]),
        ),
      ),
    );
    expect(decoded.books.single.entries.map((item) => item.orderKey), [
      7,
      3,
      0,
    ]);

    for (final invalid in ['-1', '01', '9223372036854775808', 1, true]) {
      expect(
        () => MemoJsonDocument.decode(
          utf8.encode(
            jsonEncode(
              normalDocument([
                entry('11111111-1111-4111-8111-111111111111', invalid),
              ]),
            ),
          ),
        ),
        throwsFormatException,
        reason: '非法普通笔记顺序键：$invalid',
      );
    }
  });

  test('快照校验允许普通笔记空键与非负键，拒绝负键与空卡片顺序', () {
    final book = MemoBook(
      id: _bookId,
      name: '笔记',
      type: 'normal',
      createdAt: _time,
      updatedAt: _time,
    );
    MemoEntry entry(Object? orderKey) => MemoEntry(
      id: _entryId,
      memoBookId: _bookId,
      bookType: 'normal',
      title: '笔记',
      bodyJson: '{"ops":[{"insert":"正文\\n"}]}',
      orderKey: orderKey as int?,
      createdAt: _time,
      updatedAt: _time,
    );
    expect(
      () => MemoJsonDocument.validateSnapshotBook(book, [entry(null)]),
      returnsNormally,
    );
    expect(
      () => MemoJsonDocument.validateSnapshotBook(book, [entry(0)]),
      returnsNormally,
    );
    expect(
      () => MemoJsonDocument.validateSnapshotBook(book, [entry(-1)]),
      throwsFormatException,
    );
    final cardBook = MemoBook(
      id: _bookId,
      name: '账号',
      type: 'credentials',
      createdAt: _time,
      updatedAt: _time,
    );
    final card = MemoEntry(
      id: _entryId,
      memoBookId: _bookId,
      bookType: 'credentials',
      title: '卡片',
      bodyJson: '{"fields":[]}',
      createdAt: _time,
      updatedAt: _time,
    );
    expect(
      () => MemoJsonDocument.validateSnapshotBook(cardBook, [card]),
      throwsFormatException,
    );
  });
}
