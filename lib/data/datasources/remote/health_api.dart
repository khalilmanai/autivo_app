import '../../../core/constants/endpoints/common_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../models/health.dart';

class HealthApi extends BaseApi {
  HealthApi(super.dio);

  Future<Result<HealthStatus>> checkHealth() => apiGet<HealthStatus>(
    CommonEndpoints.health,
    fromJson: (json) => HealthStatus.fromJson(json as Map<String, dynamic>),
  );
}
