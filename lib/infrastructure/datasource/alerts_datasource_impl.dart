import '../../domain/datasources/alerts_datasource.dart';
import '../../domain/entities/alert_task.dart';

class AlertsDatasourceImpl implements AlertsDatasource {
  static final List<AlertTask> _alerts = [
    AlertTask(id: '1', title: 'Basura Pendiente', assignedTo: 'Papá'),
    AlertTask(id: '2', title: 'Hora de regar plantas', assignedTo: 'Mamá'),
    AlertTask(id: '3', title: 'Pasear al perro', assignedTo: 'Hijo'),
    AlertTask(id: '4', title: 'Cerrar portón principal', assignedTo: 'Papá'),
  ];

  @override
  Future<List<AlertTask>> getPendingAlerts() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _alerts.where((task) => !task.isDone && !task.isSnoozed).toList();
  }

  @override
  Future<void> markAsDone(String id) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final index = _alerts.indexWhere((task) => task.id == id);
    if (index != -1) {
      _alerts[index] = _alerts[index].copyWith(isDone: true);
    }
  }

  @override
  Future<void> snoozeAlert(String id) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final index = _alerts.indexWhere((task) => task.id == id);
    if (index != -1) {
      _alerts[index] = _alerts[index].copyWith(isSnoozed: true);
    }
  }
}
