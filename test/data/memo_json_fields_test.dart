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
}
