import 'dart:convert';
import 'dart:typed_data';

import 'package:autivo/core/network/api_exception.dart';
import 'package:autivo/core/network/auth_interceptor.dart';
import 'package:autivo/core/storage/secure_storage_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeSecureStorageService extends SecureStorageService {
  String? access;
  String? refresh;
  bool cleared = false;

  FakeSecureStorageService({this.access, this.refresh});

  @override
  Future<String?> getAccessToken() async => access;

  @override
  Future<String?> getRefreshToken() async => refresh;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    int? accessTokenExpiresIn,
    String? refreshTokenExpiresAt,
  }) async {
    access = accessToken;
    refresh = refreshToken;
  }

  @override
  Future<void> clearAuth() async {
    cleared = true;
    access = null;
    refresh = null;
  }
}

class FakeAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;
  FakeAdapter(this.handler);
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) => handler(options);
  @override
  void close({bool force = false}) {}
}

ResponseBody jsonBody(Map<String, dynamic> data, int statusCode) {
  return ResponseBody.fromString(jsonEncode(data), statusCode, headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});
}

void main() {
  test('refreshes once for concurrent 401s and retries requests', () async {
    final storage = FakeSecureStorageService(access: 'old', refresh: 'refresh');
    var refreshCalls = 0;
    final dio = Dio(BaseOptions(baseUrl: 'http://test'));
    final interceptor = AuthInterceptor(storage, (token) async {
      refreshCalls++;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      storage.access = 'new';
    });
    interceptor.setDio(dio);
    dio.interceptors.add(interceptor);

    dio.httpClientAdapter = FakeAdapter((options) async {
      if (options.path == '/protected') {
        if (options.headers['Authorization'] == 'Bearer new') {
          return jsonBody({'ok': true}, 200);
        }
        return jsonBody({'success': false, 'error': {'code': 'UNAUTHORIZED', 'message': 'no'}}, 401);
      }
      return jsonBody({}, 404);
    });

    final results = await Future.wait([dio.get('/protected'), dio.get('/protected')]);
    expect(refreshCalls, 1);
    expect(results[0].statusCode, 200);
    expect(results[1].statusCode, 200);
    expect(storage.cleared, false);
  });

  test('does not clear auth on transient refresh failure', () async {
    final storage = FakeSecureStorageService(access: 'old', refresh: 'refresh');
    final dio = Dio(BaseOptions(baseUrl: 'http://test'));
    final interceptor = AuthInterceptor(storage, (_) async {
      throw ApiException(code: 'TIMEOUT', message: 'timeout');
    });
    interceptor.setDio(dio);
    dio.interceptors.add(interceptor);

    dio.httpClientAdapter = FakeAdapter((options) async {
      return jsonBody({'success': false, 'error': {'code': 'UNAUTHORIZED', 'message': 'no'}}, 401);
    });

    await expectLater(dio.get('/protected'), throwsA(isA<DioException>()));
    expect(storage.cleared, false);
    expect(storage.access, 'old');
  });

  test('clears auth on invalid refresh token failure', () async {
    final storage = FakeSecureStorageService(access: 'old', refresh: 'refresh');
    var authCleared = false;
    final dio = Dio(BaseOptions(baseUrl: 'http://test'));
    final interceptor = AuthInterceptor(storage, (_) async {
      throw ApiException(code: 'INVALID_REFRESH_TOKEN', message: 'bad', statusCode: 401);
    }, onAuthCleared: () async { authCleared = true; });
    interceptor.setDio(dio);
    dio.interceptors.add(interceptor);

    dio.httpClientAdapter = FakeAdapter((options) async {
      return jsonBody({'success': false, 'error': {'code': 'UNAUTHORIZED', 'message': 'no'}}, 401);
    });

    await expectLater(dio.get('/protected'), throwsA(isA<DioException>()));
    expect(storage.cleared, true);
    expect(authCleared, true);
  });
}
