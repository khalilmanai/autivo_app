import 'package:flutter/foundation.dart';

/// Development workstation's LAN address, reachable by physical devices.
const String kDefaultApiBaseUrl = 'http://192.168.100.16:5000/api/v1';

/// Default dev endpoint. Android emulators can override this with
/// `http://10.0.2.2:5000/api/v1` to reach the host machine.
const String kDevApiBaseUrl = kDefaultApiBaseUrl;

const String kStagingApiBaseUrl = 'https://staging-api.autivo.com/api/v1';
const String kProdApiBaseUrl = 'https://api.autivo.com/api/v1';

class ApiConfig {
  static String baseUrl = kDefaultApiBaseUrl;

  /// Set by [init]; kept for tests and for the startup log line.
  static String resolvedFrom = 'default';

  static void init() {
    // Build-time overrides, e.g.
    //   flutter run --dart-define=API_BASE_URL=https://api.autivo.com/api/v1
    //   flutter build apk --release --dart-define=ENV=prod
    final env = String.fromEnvironment('ENV', defaultValue: 'dev');
    final customUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');

    if (customUrl.isNotEmpty) {
      baseUrl = customUrl;
      resolvedFrom = 'API_BASE_URL';
    } else {
      switch (env) {
        case 'dev':
          baseUrl = kDevApiBaseUrl;
          resolvedFrom = 'ENV=dev';
        case 'staging':
          baseUrl = kStagingApiBaseUrl;
          resolvedFrom = 'ENV=staging';
        case 'prod':
          baseUrl = kProdApiBaseUrl;
          resolvedFrom = 'ENV=prod';
        default:
          throw ArgumentError.value(
            env,
            'ENV',
            'Expected dev, staging, or prod.',
          );
      }
    }

    baseUrl = normalizeAndValidateBaseUrl(baseUrl);
    _refusePlaintextInRelease();
  }

  /// Validates and canonicalises a base URL. Throws [ArgumentError] for
  /// anything that is not an absolute HTTP(S) URL, which is what keeps a
  /// mistyped default (a bad port, a stray space) from surfacing as an
  /// unrelated startup failure much later.
  @visibleForTesting
  static String normalizeAndValidateBaseUrl(String value) {
    final trimmed = value.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !uri.hasScheme ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.userInfo.isNotEmpty) {
      throw ArgumentError.value(
        value,
        'API_BASE_URL',
        'Expected an absolute HTTP(S) URL without credentials, query, or fragment.',
      );
    }

    final path = uri.path.replaceFirst(RegExp(r'/+$'), '');
    return uri.replace(path: path).toString();
  }

  /// A shipped build must never talk plain HTTP: every request would carry the
  /// bearer token and the password in the clear. Failing here (rather than
  /// quietly sending anyway) keeps the mistake out of an installable artifact.
  static void _refusePlaintextInRelease() {
    if (!kReleaseMode) return;
    if (Uri.parse(baseUrl).scheme != 'http') return;

    throw StateError(
      'Refusing to start a RELEASE build against a plaintext endpoint:\n'
      '  baseUrl = $baseUrl (resolved via $resolvedFrom)\n\n'
      'Rebuild with an HTTPS endpoint:\n'
      '  flutter build apk --release --dart-define=API_BASE_URL=https://api.autivo.com/api/v1\n'
      'or\n'
      '  flutter build apk --release --dart-define=ENV=prod\n\n'
      'Plain HTTP is only allowed in non-release builds.',
    );
  }
}
