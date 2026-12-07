import 'dart:convert';
import 'dart:io';

import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/data/models/memo_delta.dart';

void main() {
  final vectors =
      jsonDecode(
            File('test/fixtures/memo_delta_vectors.json').readAsStringSync(),
          )
          as Map<String, dynamic>;
  for (final sample in vectors['valid'] as List) {
    test('delta_v1 与编辑器往返 ${sample['id']}', () {
      final body = sample['body'] as Map<String, dynamic>;
      final before = jsonEncode(body);
      validateMemoDelta(body);
      expect(jsonEncode(body), before);
      final document = Document.fromJson(body['ops'] as List);
      addTearDown(document.close);
      expect(document.toPlainText(), sample['text']);
      validateMemoDelta({'ops': document.toDelta().toJson()});
    });
  }
  for (final sample in vectors['invalid'] as List) {
    test('拒绝不支持的正文 ${sample['id']}', () {
      expect(
        () => validateMemoDelta(sample['body']),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            '安全错误代码',
            'INVALID_MEMO_DELTA',
          ),
        ),
      );
    });
  }

  test('图片引用解析显示比例并按 100% 写回纯标识', () {
    const id = '9f8e7d6c-5b4a-4392-8171-60514f3e2d1c';
    expect(memoImageRefOf(id)?.percent, 100);
    expect(memoImageRefOf('$id|50')?.percent, 50);
    expect(memoImageRefOf('$id|0'), isNull);
    expect(memoImageRefOf('$id|101'), isNull);
    expect(memoImageValue(id, 100), id);
    expect(memoImageValue(id, 50), '$id|50');
  });

  test('链接只接受 http/https，长度上限为 2048', () {
    Map<String, Object> body(String link) => {
      'ops': [
        {
          'insert': 'x',
          'attributes': {'link': link},
        },
        {'insert': '\n'},
      ],
    };
    const prefix = 'https://example.com/';
    validateMemoDelta(body(prefix + 'a' * (2048 - prefix.length)));
    validateMemoDelta(body('HTTP://EXAMPLE.COM'));
    for (final link in [
      prefix + 'a' * (2049 - prefix.length),
      'javascript:alert(1)',
      'data:text/html,x',
      '/relative',
      '//example.com',
      'https://',
      'https://exa mple.com',
      '',
    ]) {
      expect(() => validateMemoDelta(body(link)), throwsFormatException);
    }
  });

  test('颜色、字号与对齐使用固定取值', () {
    Map<String, Object> body(String key, Object value) => {
      'ops': [
        {
          'insert': 'x',
          'attributes': {key: value},
        },
        {'insert': '\n'},
      ],
    };
    validateMemoDelta(body('color', '#aBc123'));
    validateMemoDelta(body('background', '#FFF59D'));
    for (final size in memoTextSizes) {
      validateMemoDelta(body('size', size));
    }
    for (final value in ['#fff', '#GGGGGG', 'red', 1]) {
      expect(
        () => validateMemoDelta(body('color', value)),
        throwsFormatException,
      );
    }
    expect(() => validateMemoDelta(body('size', '13')), throwsFormatException);
    Map<String, Object> align(String value) => {
      'ops': [
        {
          'insert': '\n',
          'attributes': {'align': value},
        },
      ],
    };
    for (final value in ['left', 'center', 'right', 'justify']) {
      validateMemoDelta(align(value));
    }
    for (final value in ['middle', 'start']) {
      expect(() => validateMemoDelta(align(value)), throwsFormatException);
    }
  });
}
