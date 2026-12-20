import 'package:flutter/foundation.dart';

/// Sync state exposed to UI. Kept small and dependency-free.
class SyncStatus extends ChangeNotifier {
  bool _online = true;
  bool _syncing = false;
  int _pendingCount = 0;
  DateTime? _lastSyncAt;
  String? _lastError;

  bool get online => _online;
  bool get syncing => _syncing;
  int get pendingCount => _pendingCount;
  DateTime? get lastSyncAt => _lastSyncAt;
  String? get lastError => _lastError;

  void setOnline(bool value) {
    if (_online == value) return;
    _online = value;
    notifyListeners();
  }

  void setSyncing(bool value) {
    if (_syncing == value) return;
    _syncing = value;
    notifyListeners();
  }

  void setPendingCount(int value) {
    if (_pendingCount == value) return;
    _pendingCount = value;
    notifyListeners();
  }

  void markSuccess() {
    _lastSyncAt = DateTime.now();
    _lastError = null;
    notifyListeners();
  }

  void setError(String? message) {
    _lastError = message;
    notifyListeners();
  }
}
