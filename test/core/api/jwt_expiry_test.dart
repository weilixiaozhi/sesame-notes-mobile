import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:sesame_notes/infrastructure/account/jwt_expiry.dart';

/// 构造只含声明的最小 JWT；签名段不参与本地过期判断。
String _jwt(Map<String, Object?> payload) {
  String segment(Map<String, Object?> value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  return '${segment({'alg': 'HS256', 'typ': 'JWT'})}.${segment(payload)}.signature';
}

void main() {
  test('读取 JWT exp 并换算为绝对时间', () {
    final expiry = DateTime.utc(2026, 12, 9, 12, 30);
    final parsed = jwtExpiry(
      _jwt({'exp': expiry.millisecondsSinceEpoch ~/ 1000}),
    );
    expect(parsed, expiry);
  });

  test('结构不合法、缺少 exp 或 exp 非数字时返回 null', () {
    expect(jwtExpiry('opaque-token'), isNull);
    expect(jwtExpiry('a.b'), isNull);
    expect(jwtExpiry('a.%%%.c'), isNull);
    expect(jwtExpiry(_jwt({'sub': 'user'})), isNull);
    expect(jwtExpiry(_jwt({'exp': 'tomorrow'})), isNull);
    expect(jwtExpiry(_jwt({'exp': 0})), isNull);
    // 载荷是数组而不是对象。
    final listPayload = base64Url
        .encode(utf8.encode('[1,2]'))
        .replaceAll('=', '');
    expect(jwtExpiry('header.$listPayload.signature'), isNull);
  });
}
