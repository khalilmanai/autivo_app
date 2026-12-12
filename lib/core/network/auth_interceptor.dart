import 'dart:async';

import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../constants/endpoints/auth_endpoints.dart';
import '../storage/secure_storage_service.dart';
import 'api_exception.dart';

typedef RefreshTokenHandler = Future<void> Function(String refreshToken);
typedef OnAuthCleared = Future<void> Function();

class AuthInterceptor extends Interceptor {
  final SecureStorageService _storage;
  final RefreshTokenHandler _refreshHandler;
  final OnAuthCleared? _onAuthCleared;
  Dio? _dio;
  Future<void>? _refreshFuture;

  AuthInterceptor(
    this._storage,
    this._refreshHandler, {
    OnAuthCleared? onAuthCleared,
  }) : _onAuthCleared = onAuthCleared;

  void setDio(Dio dio) => _dio = dio;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final accessToken = await _storage.getAccessToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    final requestPath = err.requestOptions.path;
    if (requestPath.contains(AuthEndpoints.refresh) ||
        requestPath.contains(AuthEndpoints.login) ||
        requestPath.contains(AuthEndpoints.register)) {
      handler.next(err);
      return;
    }

    try {
      _refreshFuture ??= _refreshToken();
      await _refreshFuture;
      final newToken = await _storage.getAccessToken();
      if (newToken == null || newToken.isEmpty) {
        await _clearAuth();
        handler.next(err);
        return;
      }

      err.requestOptions.headers['Authorization'] = 'Bearer $newToken';
      final dio = _dio;
      if (dio == null) {
        handler.next(err);
        return;
      }
      final response = await dio.fetch(err.requestOptions);
      handler.resolve(response);
    } on DioException catch (e) {
      // Transient network failure during retry: keep tokens.
      if (e.response == null) {
        handler.next(err);
        return;
      }
      await _clearAuth();
      handler.next(err);
    } catch (e) {
      if (_shouldClearAuth(e)) {
        await _clearAuth();
      }
      handler.next(err);
    }
  }

  bool _shouldClearAuth(Object e) {
    if (e is _AuthRefreshFailure) return e.clearAuth;
    if (e is ApiException) {
      const clearCodes = {
        ErrorCodes.invalidRefreshToken,
        ErrorCodes.expiredRefreshToken,
        ErrorCodes.refreshTokenReuseDetected,
        ErrorCodes.authenticationRequired,
        ErrorCodes.accessTokenExpired,
        ErrorCodes.invalidAccessToken,
        ErrorCodes.userNotFound,
        ErrorCodes.accountInactive,
      };
      if (clearCodes.contains(e.code)) return true;
      if (e.statusCode == 401 || e.statusCode == 403) return true;
      // Network/timeout/server errors during refresh should not wipe local session.
      return false;
    }
    return false;
  }

  Future<void> _refreshToken() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        throw const _AuthRefreshFailure(clearAuth: true);
      }
      await _refreshHandler(refreshToken);
    } finally {
      _refreshFuture = null;
    }
  }

  Future<void> _clearAuth() async {
    await _storage.clearAuth();
    await _onAuthCleared?.call();
  }
}

class _AuthRefreshFailure implements Exception {
  final bool clearAuth;
  const _AuthRefreshFailure({required this.clearAuth});
}
