import 'package:autivo/core/constants/app_constants.dart';
import 'package:autivo/core/localization/locale_controller.dart';
import 'package:autivo/core/network/api_client.dart';
import 'package:autivo/core/storage/secure_storage_service.dart';
import 'package:autivo/data/models/user.dart';
import 'package:autivo/domain/repositories/auth_repository.dart';
import 'package:autivo/domain/usecases/usecases.dart';
import 'package:autivo/presentation/viewmodels/auth_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/offline_harness.dart';

ApiException _offline() => ApiException(
  code: ErrorCodes.networkError,
  message: 'No internet connection',
);

/// Auth repository that answers from memory: every call is deterministic and
/// nothing reaches the network.
class _FakeAuthRepository implements IAuthRepository {
  Result<UserProfile> getMeResult = Result.failure(_offline());
  Result<AuthTokens> refreshResult = Result.failure(_offline());
  Result<void> logoutResult = Result.success(null);
  bool logoutThrows = false;

  int getMeCalls = 0;
  int refreshCalls = 0;
  int logoutCalls = 0;

  @override
  Future<Result<UserProfile>> getMe() async {
    getMeCalls++;
    return getMeResult;
  }

  @override
  Future<Result<AuthTokens>> refresh(String refreshToken) async {
    refreshCalls++;
    return refreshResult;
  }

  @override
  Future<Result<void>> logout({String? refreshToken}) async {
    logoutCalls++;
    if (logoutThrows) throw Exception('connection refused');
    return logoutResult;
  }

  @override
  Future<Result<AuthResult>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    UserPreferences? preferences,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Result<AuthResult>> login({
    required String email,
    required String password,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Result<void>> forgotPassword(String email) async =>
      throw UnimplementedError();

  @override
  Future<Result<void>> resetPassword({
    required String token,
    required String password,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Result<AuthResult>> googleSignIn({
    required String idToken,
    UserPreferences? preferences,
  }) async =>
      throw UnimplementedError();
}

AuthViewModel _build(IAuthRepository repo, SecureStorageService storage) =>
    AuthViewModel(
      RegisterUseCase(repo),
      LoginUseCase(repo),
      GetMeUseCase(repo),
      RefreshTokenUseCase(repo),
      LogoutUseCase(repo),
      ForgotPasswordUseCase(repo),
      ResetPasswordUseCase(repo),
      GoogleSignInUseCase(repo),
      storage,
      LocaleController(),
    );

/// A storage pre-loaded with a previous online session.
FakeSecureStorageService _signedInStorage({bool expired = false}) =>
    FakeSecureStorageService()
      ..userId = 'user-1'
      ..accessToken = 'access-token'
      ..refreshToken = 'refresh-token'
      ..accessTokenExpired = expired
      ..cachedProfile = sampleProfileJson();

void main() {
  group('startup with no connection', () {
    test('keeps the session and restores the cached profile', () async {
      final repo = _FakeAuthRepository();
      final storage = _signedInStorage();
      final vm = _build(repo, storage);

      final loggedIn = await vm.tryAutoLogin();

      expect(loggedIn, isTrue);
      expect(vm.isAuthenticated, isTrue);
      expect(vm.isOfflineSession, isTrue);
      expect(vm.user?.id, 'user-1');
      expect(vm.user?.email, 'driver@example.com');
      expect(storage.clearAuthCalls, 0);
      expect(storage.refreshToken, 'refresh-token');
    });

    test('keeps the session when the access token has expired offline',
        () async {
      final repo = _FakeAuthRepository();
      final storage = _signedInStorage(expired: true);
      final vm = _build(repo, storage);

      final loggedIn = await vm.tryAutoLogin();

      expect(loggedIn, isTrue);
      expect(vm.isAuthenticated, isTrue);
      expect(vm.isOfflineSession, isTrue);
      expect(vm.user?.id, 'user-1');
      // A network failure must never be mistaken for a rejected token.
      expect(storage.clearAuthCalls, 0);
      expect(storage.refreshToken, 'refresh-token');
      expect(repo.refreshCalls, 1);
    });

    test('keeps the session when getMe fails for any non-auth reason',
        () async {
      final repo = _FakeAuthRepository()
        ..getMeResult = Result.failure(
          ApiException(code: ErrorCodes.unknownError, message: 'boom', statusCode: 500),
        );
      final storage = _signedInStorage();
      final vm = _build(repo, storage);

      final loggedIn = await vm.tryAutoLogin();

      expect(loggedIn, isTrue);
      expect(vm.isAuthenticated, isTrue);
      expect(storage.clearAuthCalls, 0);
    });

    test('does not call the network at all when no session was stored',
        () async {
      final repo = _FakeAuthRepository();
      final vm = _build(repo, FakeSecureStorageService());

      final loggedIn = await vm.tryAutoLogin();

      expect(loggedIn, isFalse);
      expect(vm.isAuthenticated, isFalse);
      expect(repo.getMeCalls, 0);
      expect(repo.refreshCalls, 0);
    });
  });

  group('a genuinely rejected session', () {
    test('an invalid refresh token still signs the user out', () async {
      final repo = _FakeAuthRepository()
        ..refreshResult = Result.failure(
          ApiException(
            code: ErrorCodes.invalidRefreshToken,
            message: 'revoked',
            statusCode: 401,
          ),
        );
      final storage = _signedInStorage(expired: true);
      final vm = _build(repo, storage);

      final loggedIn = await vm.tryAutoLogin();

      expect(loggedIn, isFalse);
      expect(vm.isAuthenticated, isFalse);
      expect(storage.clearAuthCalls, 1);
    });

    test('a 401 from getMe still signs the user out', () async {
      final repo = _FakeAuthRepository()
        ..getMeResult = Result.failure(
          ApiException(code: ErrorCodes.unauthorized, message: 'no', statusCode: 401),
        );
      final storage = _signedInStorage();
      final vm = _build(repo, storage);

      final loggedIn = await vm.tryAutoLogin();

      expect(loggedIn, isFalse);
      expect(vm.isAuthenticated, isFalse);
      expect(storage.clearAuthCalls, 1);
    });
  });

  group('signing out', () {
    test('clears the local session even when the server is unreachable',
        () async {
      final repo = _FakeAuthRepository()..logoutThrows = true;
      final storage = _signedInStorage();
      final vm = _build(repo, storage);
      await vm.tryAutoLogin();
      expect(vm.isAuthenticated, isTrue);

      await vm.logout();

      expect(vm.isAuthenticated, isFalse);
      expect(vm.user, isNull);
      expect(storage.accessToken, isNull);
      expect(storage.refreshToken, isNull);
      expect(storage.cachedProfile, isNull);
      expect(storage.clearAuthCalls, 1);
      // The remote call was still attempted, best effort.
      expect(repo.logoutCalls, 1);
    });
  });
}
