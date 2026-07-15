import '../entities/alert_task.dart';

abstract class AlertsDatasource {
  Future<List<AlertTask>> getPendingAlerts();
  Future<void> markAsDone(String id);
  Future<void> snoozeAlert(String id);
}
