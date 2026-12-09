import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/infrastructure/api/api_interceptors.dart';

class _CaptureAdapter implements HttpClientAdapter {
  _CaptureAdapter(this.observed);

  final Map<String, Duration?> observed;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    observed[options.path] = options.receiveTimeout;
    return ResponseBody.fromString(
      '{}',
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
  test('认证请求使用独立收包上限，业务请求保持原值', () async {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://test.invalid',
        receiveTimeout: const Duration(seconds: 3),
      ),
    );
    dio.interceptors.add(
      const AuthRequestTimeoutInterceptor(
        receiveTimeout: Duration(seconds: 15),
      ),
    );
    final observed = <String, Duration?>{};
    dio.httpClientAdapter = _CaptureAdapter(observed);

    await dio.get<void>('/api/v1/health');
    await dio.post<void>('/api/v1/auth/refresh');

    expect(observed['/api/v1/health'], const Duration(seconds: 3));
    expect(observed['/api/v1/auth/refresh'], const Duration(seconds: 15));
    dio.close(force: true);
  });
}
