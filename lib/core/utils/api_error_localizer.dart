import '../../l10n/translations/strings.g.dart';
import '../constants/app_constants.dart';
import '../network/api_exception.dart';

/// Localizes an [ApiException], falling back to a generic error message when
/// no exception is present.
String localizeApiException(
  ApiException? error,
  Translations t, {
  String? fallback,
}) {
  if (error == null) return fallback ?? t.common.error;
  return localizeApiError(error.code, t, fallback: error.message);
}

String localizeApiError(String code, Translations t, {String? fallback}) {
  switch (code) {
    // Auth
    case ErrorCodes.invalidCredentials:
      return t.errors.invalidCredentials;
    case ErrorCodes.authenticationRequired:
    case ErrorCodes.invalidAccessToken:
    case ErrorCodes.accessTokenExpired:
    case ErrorCodes.invalidRefreshToken:
    case ErrorCodes.expiredRefreshToken:
    case ErrorCodes.refreshTokenReuseDetected:
    case ErrorCodes.invalidPasswordResetToken:
    case ErrorCodes.invalidPassword:
      return t.errors.sessionExpired;
    case ErrorCodes.invalidGoogleToken:
    case ErrorCodes.googleNoEmail:
    case ErrorCodes.googleSignInDisabled:
      return t.auth.googleSignInDisabled;

    // User
    case ErrorCodes.userNotFound:
      return t.errors.userNotFound;
    case ErrorCodes.accountInactive:
      return t.errors.accountInactive;
    case ErrorCodes.emailAlreadyExists:
      return t.errors.emailAlreadyExists;

    // Car
    case ErrorCodes.carNotFound:
      return t.errors.carNotFound;
    case ErrorCodes.vinAlreadyExistsInGarage:
      return t.errors.vinAlreadyExistsInGarage;
    case ErrorCodes.invalidVinFormat:
      return t.errors.invalidVinFormat;
    case ErrorCodes.vinDecodeFailed:
      return t.errors.vinDecodeFailed;
    case ErrorCodes.licensePlateAlreadyExists:
      return t.errors.licensePlateAlreadyExists;
    case ErrorCodes.maintenanceNotFound:
      return t.errors.maintenanceNotFound;

    // Marketplace
    case ErrorCodes.listingNotFound:
    case ErrorCodes.offerNotFound:
    case ErrorCodes.conversationNotFound:
      return t.errors.notFound;
    case ErrorCodes.listingAlreadyExists:
    case ErrorCodes.listingNotActive:
    case ErrorCodes.offerAlreadyAccepted:
      return t.errors.conflict;
    case ErrorCodes.offersDisabled:
    case ErrorCodes.discussionClosed:
      return t.errors.accessDenied;

    // Permissions
    case ErrorCodes.forbidden:
    case ErrorCodes.accessDenied:
      return t.errors.accessDenied;

    // Validation
    case ErrorCodes.validationError:
      return t.errors.validationError;
    case ErrorCodes.missingParameter:
      return t.errors.missingParameter;
    case ErrorCodes.malformedJson:
      return t.errors.malformedJson;

    // Resource
    case ErrorCodes.notFound:
      return t.errors.notFound;
    case ErrorCodes.conflict:
      return t.errors.conflict;
    case ErrorCodes.rateLimitExceeded:
      return t.errors.rateLimitExceeded;

    // System
    case ErrorCodes.internalServerError:
    case ErrorCodes.routeNotFound:
      return t.errors.internalServerError;

    // Frontend-only
    case ErrorCodes.timeout:
    case ErrorCodes.networkError:
      return t.errors.networkError;

    case ErrorCodes.unknownError:
      return t.errors.unknownError;

    default:
      return fallback ?? t.errors.unknownError;
  }
}
