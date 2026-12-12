import 'package:flutter/foundation.dart';

import '../../core/network/api_exception.dart';
import '../../data/models/health.dart';
import '../../domain/usecases/usecases.dart';

class DiagnosticsViewModel extends ChangeNotifier {
  final CheckHealthUseCase _checkHealthUseCase;

  DiagnosticsViewModel(this._checkHealthUseCase);

  bool _isLoading = false;
  ApiException? _error;
  HealthStatus? _status;

  bool get isLoading => _isLoading;
  ApiException? get error => _error;
  HealthStatus? get status => _status;

  Future<bool> checkHealth() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _checkHealthUseCase(null);

    _isLoading = false;
    if (result.isSuccess) {
      _status = result.data;
      notifyListeners();
      return true;
    } else {
      _error = result.error!;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
