import 'package:dio/dio.dart';
import 'package:sesame_notes/core/logging/logger_service.dart';

/// 当前客户端能力级别；服务端据此投影与合并当前客户端无法识别的未来字段。
const currentClientLevel = 2;

/// 能力级别头名称：请求携带客户端级别，响应回显服务端实际采纳的级别。
const clientLevelHeader = 'x-sesame-client-level';

/// 服务端能力状态：按服务端 origin 缓存响应回显的实际采纳级别。
///
/// 只有服务端明确回显 `>= 1` 时才理解分摊与账号字段的稳定标识；回显 `>= 2`
/// 时才理解普通笔记的非空顺序键。旧服务端、中间层剥离回显或尚未收到响应时
/// 都按 0 处理，上报载荷不得携带对应能力字段。
class ServerCapabilities {
  /// 支持稳定标识所需的最低服务端能力级别。
  static const stableIdLevel = 1;

  /// 支持普通笔记非空 order_key 所需的最低服务端能力级别。
  static const memoNormalOrderLevel = 2;

  /// 每个 origin 最近一次观察到的采纳级别。
  final Map<String, int> _levels = <String, int>{};

  /// 记录一次服务端回显；头缺失或非法表示服务端按 0 采纳本次请求。
  void observe(String origin, String? echo) {
    _levels[origin] = _parseLevel(echo);
  }

  /// 读取指定服务地址的能力级别；尚未观察到回显时按 0 处理。
  int levelFor(String baseUrl) {
    final uri = Uri.tryParse(baseUrl);
    // 空地址或非层级地址没有可隔离的 origin，视为旧服务端。
    if (uri == null || !uri.hasAuthority) return 0;
    return _levels[uri.origin] ?? 0;
  }

  /// 稳定标识是否可用：载荷构造点只读取这一判定，不试错、不重试。
  bool stableIdsSupported(String baseUrl) => levelFor(baseUrl) >= stableIdLevel;

  /// 普通笔记非空顺序键是否可用：级别 2 同时包含级别 1 的稳定标识能力。
  bool memoNormalOrderSupported(String baseUrl) =>
      levelFor(baseUrl) >= memoNormalOrderLevel;

  /// 只接受十进制整数；重复头或代理拼出的其他形状一律按 0 处理。
  static int _parseLevel(String? echo) {
    if (echo == null || !RegExp(r'^\d+$').hasMatch(echo)) return 0;
    return int.tryParse(echo) ?? 0;
  }
}

/// 从每一个成功或错误响应读取能力级别回显，更新共享的服务端能力状态。
class ServerCapabilityInterceptor extends Interceptor {
  /// 复用全局能力状态，按响应所在 origin 分别记录。
  ServerCapabilityInterceptor(this._capabilities);

  final ServerCapabilities _capabilities;

  /// 成功响应在业务拦截器之前观察，避免后续转换丢失原始响应头。
  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _observe(response.requestOptions.uri, response.headers);
    handler.next(response);
  }

  /// 错误响应同样携带回显（含旧服务端缺失头的情况），必须参与能力判定。
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final response = err.response;
    if (response != null) {
      _observe(response.requestOptions.uri, response.headers);
    }
    handler.next(err);
  }

  /// 单值解析失败不能影响业务响应，保持此前已知级别或按缺失处理。
  void _observe(Uri uri, Headers headers) {
    try {
      final values = headers[clientLevelHeader];
      _capabilities.observe(
        uri.origin,
        values != null && values.length == 1 ? values.single : null,
      );
    } catch (error) {
      logger.warning('ApiClient', '客户端级别回显解析失败', safeErrorSummary(error));
    }
  }
}
