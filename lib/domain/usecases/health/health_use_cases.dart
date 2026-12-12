import '../../../core/network/api_client.dart';
import '../../../data/models/health.dart';
import '../../repositories/health_repository.dart';
import '../use_case.dart';

class CheckHealthUseCase extends UseCase<HealthStatus, void> {
  final IHealthRepository _repository;

  CheckHealthUseCase(this._repository);

  @override
  Future<Result<HealthStatus>> call(void _) => _repository.checkHealth();
}
