import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/infrastructure/api/client_level.dart';

/// 固定回显头与状态码的传输桩，只验证拦截器对响应头的观察行为。
class _EchoAdapter implements HttpClientAdapter {
  _EchoAdapter(this.headers, {this.statusCode = 200});

  final Map<String, List<String>> headers;
  final int statusCode;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString('{}', statusCode, headers: headers);

  @override
  void close({bool force = false}) {}
}

void main() {
  group('服务端能力状态', () {
    test('当前客户端能力级别为 2，level2 同时包含 level1 能力', () {
      expect(currentClientLevel, 2);
    });

    test('回显 1 才支持稳定标识，回显消失后按 0 处理', () {
      final capabilities = ServerCapabilities();
      expect(
        capabilities.stableIdsSupported('https://api.test'),
        isFalse,
        reason: '尚未观察到回显时按旧服务端处理',
      );
      expect(
        capabilities.memoNormalOrderSupported('https://api.test'),
        isFalse,
        reason: '顺序键能力要求回显级别 >= 2',
      );

      capabilities.observe('https://api.test', '1');
      expect(capabilities.levelFor('https://api.test'), 1);
      expect(capabilities.stableIdsSupported('https://api.test'), isTrue);
      expect(
        capabilities.memoNormalOrderSupported('https://api.test'),
        isFalse,
        reason: '级别 1 服务端不接受普通笔记非空顺序键',
      );

      capabilities.observe('https://api.test', '0');
      expect(capabilities.stableIdsSupported('https://api.test'), isFalse);
      expect(
        capabilities.memoNormalOrderSupported('https://api.test'),
        isFalse,
      );

      capabilities.observe('https://api.test', '1');
      capabilities.observe('https://api.test', null);
      expect(
        capabilities.levelFor('https://api.test'),
        0,
        reason: '响应不再回显说明服务端按 0 采纳',
      );
    });

    test('回显 2 时稳定标识与普通笔记顺序键同时可用', () {
      final capabilities = ServerCapabilities();
      capabilities.observe('https://api.test', '2');
      expect(capabilities.stableIdsSupported('https://api.test'), isTrue);
      expect(capabilities.memoNormalOrderSupported('https://api.test'), isTrue);

      capabilities.observe('https://api.test', '1');
      expect(
        capabilities.memoNormalOrderSupported('https://api.test'),
        isFalse,
        reason: '能力随最近一次回显降级',
      );
    });

    test('非法回显一律按 0 处理', () {
      final capabilities = ServerCapabilities();
      for (final echo in ['', 'abc', '1.5', ' 1', '-1', '1, 2']) {
        capabilities.observe('https://api.test', echo);
        expect(
          capabilities.levelFor('https://api.test'),
          0,
          reason: '回显 "$echo" 不是单值十进制整数',
        );
      }
    });

    test('按 origin 隔离，路径不影响缓存', () {
      final capabilities = ServerCapabilities();
      capabilities.observe('https://api.test', '2');
      expect(capabilities.stableIdsSupported('https://api.test/v1'), isTrue);
      expect(
        capabilities.memoNormalOrderSupported('https://api.test/v1'),
        isTrue,
      );
      expect(
        capabilities.memoNormalOrderSupported('https://other.test'),
        isFalse,
      );
      expect(
        capabilities.memoNormalOrderSupported('https://api.test:8443'),
        isFalse,
      );
      expect(capabilities.memoNormalOrderSupported(''), isFalse);
    });
  });

  group('能力回显拦截器', () {
    test('成功响应按 origin 更新能力状态', () async {
      final capabilities = ServerCapabilities();
      final dio = Dio(BaseOptions(baseUrl: 'https://one.test'));
      dio.httpClientAdapter = _EchoAdapter({
        clientLevelHeader: ['2'],
      });
      dio.interceptors.add(ServerCapabilityInterceptor(capabilities));

      await dio.get<dynamic>('/api/v1/auth/session');

      expect(capabilities.levelFor('https://one.test'), 2);
      expect(capabilities.stableIdsSupported('https://one.test'), isTrue);
      expect(capabilities.memoNormalOrderSupported('https://one.test'), isTrue);
      expect(
        capabilities.memoNormalOrderSupported('https://two.test'),
        isFalse,
      );
    });

    test('错误响应同样参与能力判定：回显缺失回退为 0', () async {
      final capabilities = ServerCapabilities();
      capabilities.observe('https://one.test', '1');
      final dio = Dio(BaseOptions(baseUrl: 'https://one.test'));
      dio.httpClientAdapter = _EchoAdapter({}, statusCode: 400);
      dio.interceptors.add(ServerCapabilityInterceptor(capabilities));

      await expectLater(
        dio.post<dynamic>('/api/v1/sync/push'),
        throwsA(isA<DioException>()),
      );

      expect(
        capabilities.stableIdsSupported('https://one.test'),
        isFalse,
        reason: '旧服务端或剥离回显的代理按 0 采纳请求',
      );
    });

    test('错误响应回显更高能力时同样更新', () async {
      final capabilities = ServerCapabilities();
      final dio = Dio(BaseOptions(baseUrl: 'https://one.test'));
      dio.httpClientAdapter = _EchoAdapter({
        clientLevelHeader: ['1'],
      }, statusCode: 409);
      dio.interceptors.add(ServerCapabilityInterceptor(capabilities));

      await expectLater(
        dio.post<dynamic>('/api/v1/sync/push'),
        throwsA(isA<DioException>()),
      );

      expect(capabilities.stableIdsSupported('https://one.test'), isTrue);
    });

    test('重复回显头无法确定采纳级别时按 0 处理', () async {
      final capabilities = ServerCapabilities();
      final dio = Dio(BaseOptions(baseUrl: 'https://one.test'));
      dio.httpClientAdapter = _EchoAdapter({
        clientLevelHeader: ['1', '1'],
      });
      dio.interceptors.add(ServerCapabilityInterceptor(capabilities));

      await dio.get<dynamic>('/api/v1/auth/session');

      expect(capabilities.levelFor('https://one.test'), 0);
    });
  });
}
