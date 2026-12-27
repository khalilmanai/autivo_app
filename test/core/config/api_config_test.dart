import 'dart:io' show Platform;

import 'package:autivo/core/config/api_config.dart';
import 'package:autivo/core/constants/endpoints/auth_endpoints.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final expectedHost = Platform.isAndroid ? '10.0.2.2' : 'localhost';

  test('uses the local backend API by default', () {
    final uri = Uri.parse(ApiConfig.baseUrl);

    expect(ApiConfig.baseUrl, kDefaultApiBaseUrl);
    expect(uri.scheme, 'http');
    expect(uri.host, expectedHost);
    expect(uri.port, 5000);
    expect(uri.path, '/api/v1');
  });

  test('derives the WebSocket origin from the API base URL', () {
    final wsUri = Uri.parse(ApiConfig.wsBaseUrl);

    expect(wsUri.scheme, 'ws');
    expect(wsUri.host, expectedHost);
    expect(wsUri.port, 5000);
    expect(wsUri.path, '');
  });

  test('sends login requests to the versioned API path', () async {
    final dio = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl));
    RequestOptions? request;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          handler.resolve(Response(requestOptions: options, statusCode: 200));
        },
      ),
    );

    await dio.post<void>(AuthEndpoints.login);

    expect(request?.uri.path, '/api/v1/auth/login');
  });
}
