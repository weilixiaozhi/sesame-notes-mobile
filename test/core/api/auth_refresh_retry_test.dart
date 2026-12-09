import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_api_client/sesame_api_client.dart';

import 'package:sesame_notes/infrastructure/account/auth_service.dart';
import 'package:sesame_notes/infrastructure/account/device_identity.dart';
import 'package:sesame_notes/infrastructure/account/secure_account_store.dart';

/// 按尝试序号生成响应；挂起的尝试只在取消时结束，用于验证单次请求超时。
class _ScriptedAdapter implements HttpClientAdapter {
  _ScriptedAdapter(this.respond);

  final Future<ResponseBody> Function(
    int attempt,
    RequestOptions options,
    Future<void>? cancelFuture,
  )
  respond;
  int attempts = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    attempts++;
    return respond(attempts, options, cancelFuture);
  }

  @override
  void close({bool force = false}) {}
}

class _FixedDeviceIdStore implements DeviceIdStore {
  @override
  Future<String?> read() async => 'fixed-installation-id';

  @override
  Future<void> write(String id) async {}
}

const _credential = ActiveCredential(
  userId: 'old-user',
  deviceId: 'old-device',
  refreshToken: 'old-refresh',
);

ResponseBody _session() => ResponseBody.fromString(
  jsonEncode({
    'access_token': 'new-access',
    'refresh_token': 'new-refresh',
    'token_type': 'Bearer',
    'expires_in': 900,
    'device_id': 'old-device',
    'scopes': ['sync:read'],
    'user': {
      'user_id': 'old-user',
      'sesame_number': '123456789',
      'display_name': '旧账号',
      'avatar_url': null,
      'avatar_version': 0,
      'phone': '+8613800138000',
      'gender': 'UNSPECIFIED',
      'is_admin': false,
    },
  }),
  200,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

ResponseBody _error(int status, String code) => ResponseBody.fromString(
  jsonEncode({'code': code}),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

DioException _timeout(RequestOptions options) => DioException(
  requestOptions: options,
  type: DioExceptionType.connectionTimeout,
);

AuthService _service(SesameApiClient client) => AuthService(
  client: client,
  identity: DeviceIdentity(_FixedDeviceIdStore()),
  refreshAttemptTimeout: const Duration(milliseconds: 100),
  refreshRetryBudget: const Duration(milliseconds: 600),
  refreshRetryDelays: const [Duration.zero, Duration.zero, Duration.zero],
);

void main() {
  test('超时后立即重试，返回服务端已轮换的新凭证', () async {
    final client = SesameApiClient(basePathOverride: 'http://test.local');
    final adapter = _ScriptedAdapter(
      (attempt, options, _) async =>
          attempt == 1 ? throw _timeout(options) : _session(),
    );
    client.dio.httpClientAdapter = adapter;

    final refreshed = await _service(client).refresh(credential: _credential);

    expect(adapter.attempts, 2);
    expect(refreshed.refreshToken, 'new-refresh');
    expect(refreshed.session.accessToken, 'new-access');
  });

  test('服务端明确判定凭证失效时不重试', () async {
    final client = SesameApiClient(basePathOverride: 'http://test.local');
    final adapter = _ScriptedAdapter(
      (_, options, _) async => _error(401, 'INVALID_REFRESH_TOKEN'),
    );
    client.dio.httpClientAdapter = adapter;

    await expectLater(
      _service(client).refresh(credential: _credential),
      throwsA(
        isA<DioException>().having(
          (error) => error.response?.statusCode,
          'status',
          401,
        ),
      ),
    );
    expect(adapter.attempts, 1, reason: '业务 401 已经是最终结果');
  });

  test('可重试失败用尽次数后抛出最后一次真实错误', () async {
    final client = SesameApiClient(basePathOverride: 'http://test.local');
    final adapter = _ScriptedAdapter(
      (_, options, _) async => throw _timeout(options),
    );
    client.dio.httpClientAdapter = adapter;

    await expectLater(
      _service(client).refresh(credential: _credential),
      throwsA(
        isA<DioException>().having(
          (error) => error.type,
          'type',
          DioExceptionType.connectionTimeout,
        ),
      ),
    );
    expect(adapter.attempts, 4, reason: '一次首试加三次重试');
  });

  test('单次请求挂起时按收包上限取消并重试', () async {
    final client = SesameApiClient(basePathOverride: 'http://test.local');
    final adapter = _ScriptedAdapter((attempt, options, cancelFuture) {
      if (attempt > 1) return Future.value(_session());
      // 首个请求一直不返回，只有取消才结束，模拟回执永远到不了的弱网。
      final pending = Completer<ResponseBody>();
      cancelFuture?.whenComplete(() {
        if (!pending.isCompleted) {
          pending.completeError(
            DioException(
              requestOptions: options,
              type: DioExceptionType.cancel,
            ),
          );
        }
      });
      return pending.future;
    });
    client.dio.httpClientAdapter = adapter;

    final refreshed = await _service(client).refresh(credential: _credential);

    expect(adapter.attempts, 2);
    expect(refreshed.refreshToken, 'new-refresh');
  });
}
