import 'dart:io' show Platform;

/// Local backend base URL.
///
/// The Android emulator reaches the host machine through `10.0.2.2`; iOS
/// simulators and desktop builds use `localhost`. For a physical device on the
/// same Wi-Fi, pass `--dart-define=API_BASE_URL=http://<LAN_IP>:5000/api/v1`.
const String _overrideApiBaseUrl = String.fromEnvironment('API_BASE_URL');

String get _localHost => Platform.isAndroid ? '10.0.2.2' : 'localhost';

String get kDefaultApiBaseUrl =>
    _overrideApiBaseUrl.isEmpty
        ? 'http://$_localHost:5000/api/v1'
        : _overrideApiBaseUrl;

/// WebSocket base URL derived from the API base URL (`http` -> `ws`).
String get kDefaultWsBaseUrl => kDefaultApiBaseUrl
    .replaceFirst('http', 'ws')
    .replaceFirst(RegExp(r'/api/v1/?$'), '');

class ApiConfig {
  static String get baseUrl => kDefaultApiBaseUrl;
  static String get wsBaseUrl => kDefaultWsBaseUrl;
}
