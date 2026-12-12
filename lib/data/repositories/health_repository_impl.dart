import '../../core/network/api_client.dart';
import '../../domain/repositories/health_repository.dart';
import '../datasources/remote/health_api.dart';
import '../models/health.dart';

class HealthRepository implements IHealthRepository {
  final HealthApi _api;

  HealthRepository(this._api);

  @override
  Future<Result<HealthStatus>> checkHealth() => _api.checkHealth();
}
