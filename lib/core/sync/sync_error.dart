import '../constants/app_constants.dart';
import '../network/api_exception.dart';
import 'connectivity_service.dart';

/// A retryable failure. [retryAfter] is used verbatim when the server supplied
/// a `Retry-After` header (typically on 429/503).
class SyncRetryException implements Exception {
  final Duration? retryAfter;
  final Object? cause;

  const SyncRetryException({this.retryAfter, this.cause});

  @override
  String toString() => cause?.toString() ?? 'Retryable sync failure';
}

/// A failure that will never succeed by replaying the same operation again
/// (validation, conflict, auth-invalid). It is moved to the failed queue and
/// surfaced to the user instead of being retried in the background.
class SyncPermanentException implements Exception {
  final String message;
  const SyncPermanentException(this.message);

  @override
  String toString() => message;
}

/// Maps transport/API errors to the retry policy used by [SyncService].
Object mapSyncError(Object error) {
  if (error is SyncPermanentException || error is SyncRetryException) {
    return error;
  }
  if (error is! ApiException) return SyncRetryException(cause: error);

  final code = error.code;
  const authInvalidCodes = {
    ErrorCodes.authenticationRequired,
    ErrorCodes.unauthorized,
    ErrorCodes.invalidAccessToken,
    ErrorCodes.accessTokenExpired,
    ErrorCodes.invalidRefreshToken,
    ErrorCodes.expiredRefreshToken,
    ErrorCodes.refreshTokenReuseDetected,
    ErrorCodes.forbidden,
    ErrorCodes.accessDenied,
    ErrorCodes.userNotFound,
    ErrorCodes.accountInactive,
  };
  const nonRetryableCodes = {
    ErrorCodes.validationError,
    ErrorCodes.missingParameter,
    ErrorCodes.malformedJson,
    ErrorCodes.conflict,
    ErrorCodes.notFound,
    ErrorCodes.invalidVinFormat,
    ErrorCodes.vinAlreadyExistsInGarage,
    ErrorCodes.invalidPassword,
    ErrorCodes.emailAlreadyExists,
    ErrorCodes.invalidGoogleToken,
    ErrorCodes.googleNoEmail,
  };

  if (authInvalidCodes.contains(code) ||
      nonRetryableCodes.contains(code) ||
      error.statusCode == 401 ||
      error.statusCode == 403 ||
      (error.statusCode != null &&
          error.statusCode! >= 400 &&
          error.statusCode! < 500 &&
          !SyncBackoff.isRetryableStatus(error.statusCode))) {
    return SyncPermanentException(error.message);
  }

  if (!SyncBackoff.isRetryableStatus(error.statusCode) &&
      error.statusCode != null) {
    return SyncPermanentException(error.message);
  }

  // Network, timeout, 408, 429 and 5xx are retryable. Retry-After wins over
  // the computed jitter when present.
  return SyncRetryException(retryAfter: error.retryAfter, cause: error);
}
