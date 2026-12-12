import 'package:equatable/equatable.dart';

class HealthStatus extends Equatable {
  final String status;
  final String service;
  final DateTime timestamp;

  const HealthStatus({
    required this.status,
    required this.service,
    required this.timestamp,
  });

  factory HealthStatus.fromJson(Map<String, dynamic> json) => HealthStatus(
    status: json['status'] as String? ?? '',
    service: json['service'] as String? ?? '',
    timestamp: DateTime.parse(json['timestamp'] as String),
  );

  @override
  List<Object?> get props => [status, service, timestamp];
}
