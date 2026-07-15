import '../../domain/datasources/alerts_datasource.dart';
import '../../domain/entities/alert_task.dart';
import '../../domain/repositories/alerts_repository.dart';

class AlertsRepositoryImpl implements AlertsRepository {
  final AlertsDatasource datasource;

  AlertsRepositoryImpl(this.datasource);

  @override
  Future<List<AlertTask>> getPendingAlerts() => datasource.getPendingAlerts();

  @override
  Future<void> markAsDone(String id) => datasource.markAsDone(id);

  @override
  Future<void> snoozeAlert(String id) => datasource.snoozeAlert(id);
}
