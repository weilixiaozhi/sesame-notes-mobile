import 'dart:convert';

/// 读取 JWT 的 `exp` 声明并换算为绝对时间。
///
/// 只解析载荷用于本地判断会话是否还值得恢复，不校验签名：令牌有效性
/// 始终由服务端裁决，本地提前判断仅用于避免发出必然 401 的请求。
/// 结构不合法、载荷不是对象或缺少合法 `exp` 时返回 null。
DateTime? jwtExpiry(String token) {
  try {
    final segments = token.split('.');
    if (segments.length != 3) return null;
    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(segments[1]))),
    );
    if (payload is! Map) return null;
    final exp = payload['exp'];
    if (exp is! num) return null;
    final seconds = exp.toInt();
    if (seconds <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
  } catch (_) {
    return null;
  }
}
