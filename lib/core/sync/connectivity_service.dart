import 'dart:async';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Lightweight connectivity signal used to trigger sync.
/// We treat "not none" as potentially online; actual API calls confirm reachability.
class ConnectivityService extends ChangeNotifier {
  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _sub;
  bool _isOnline = true;

  ConnectivityService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  bool get isOnline => _isOnline;

  Future<void> init() async {
    final results = await _connectivity.checkConnectivity();
    _setFromResults(results);
    _sub = _connectivity.onConnectivityChanged.listen(_setFromResults);
  }

  void _setFromResults(List<ConnectivityResult> results) {
    final next = results.any((r) => r != ConnectivityResult.none);
    if (next == _isOnline) return;
    _isOnline = next;
    notifyListeners();
  }

  /// Drives the same code path as a real connectivity change, so tests can
  /// simulate losing and regaining the network without a platform channel.
  @visibleForTesting
  void debugSetOnline(bool online) =>
      _setFromResults([online ? ConnectivityResult.wifi : ConnectivityResult.none]);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

/// Full-jitter exponential backoff.
class SyncBackoff {
  static const Duration base = Duration(seconds: 2);
  static const Duration cap = Duration(seconds: 60);
  static const int maxAutoAttempts = 8;

  static Duration delayForAttempt(int attempt, {Random? random}) {
    final r = random ?? Random();
    final exp = min(
      cap.inMilliseconds,
      base.inMilliseconds * pow(2, attempt).toInt(),
    );
    return Duration(milliseconds: r.nextInt(exp + 1));
  }

  static bool isRetryableStatus(int? status) {
    if (status == null) return true; // network/timeout
    return status == 408 || status == 429 || status >= 500;
  }
}
