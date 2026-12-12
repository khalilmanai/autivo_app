import '../../core/network/api_client.dart';
import '../../data/models/health.dart';

abstract class IHealthRepository {
  Future<Result<HealthStatus>> checkHealth();
}
