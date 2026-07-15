import '../entities/alert_task.dart';

abstract class AlertsRepository {
  Future<List<AlertTask>> getPendingAlerts();
  Future<void> markAsDone(String id);
  Future<void> snoozeAlert(String id);
}
