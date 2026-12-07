import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/data/models/memo_fields.dart';

const _fieldId = '9f8e7d6c-5b4a-4392-8171-60514f3e2d1c';
const _derivedId = '1a2b3c4d-5e6f-5a70-8b91-c2d3e4f5a6b7';

void main() {
  test('旧字段 JSON 没有 ID 仍然合法，解析与编码保持无 ID 形状', () {
    const body = {
      'fields': [
        {'label': '账号', 'value': 'alice'},
        {'label': '密码', 'value': ''},
      ],
    };
    expect(() => validateMemoFields(body), returnsNormally);
    final fields = memoFieldsOf(body);
    expect(fields.map((field) => field.id), [null, null]);
    expect(jsonDecode(encodeMemoFields(fields)), body);
  });

  test('新旧字段 ID 往返保持原值', () {
    final body = {
      'fields': [
        {'label': '账号', 'value': 'alice', 'id': _fieldId},
        {'label': '密码', 'value': 'secret', 'id': _derivedId},
      ],
    };
    expect(() => validateMemoFields(body), returnsNormally);
    final fields = memoFieldsOf(body);
    expect(fields.map((field) => field.id), [_fieldId, _derivedId]);
    expect(jsonDecode(encodeMemoFields(fields)), body);
  });

  test('字段 ID 只接受非空 UUID 字符串', () {
    for (final id in <Object?>[
      null,
      '',
      'not-a-uuid',
      7,
      _fieldId.toUpperCase(),
    ]) {
      final body = {
        'fields': [
          {'label': '账号', 'value': 'alice', 'id': id},
        ],
      };
      expect(
        () => validateMemoFields(body),
        throwsFormatException,
        reason: '字段 ID $id 应被拒绝',
      );
    }
  });

  test('未知字段键仍被拒绝', () {
    expect(
      () => validateMemoFields({
        'fields': [
          {'label': '账号', 'value': 'alice', 'future': true},
        ],
      }),
      throwsFormatException,
    );
  });

  test('交换格式导出只保留 label 与 value', () {
    final body = {
      'fields': [
        {'label': '账号', 'value': 'alice', 'id': _fieldId},
        {'label': '密码', 'value': 'secret'},
      ],
    };
    expect(memoFieldsBodyForExport(body), {
      'fields': [
        {'label': '账号', 'value': 'alice'},
        {'label': '密码', 'value': 'secret'},
      ],
    });
  });
}
