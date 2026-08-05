import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/datasources/alerts_datasource.dart';
import '../../domain/entities/alert_task.dart';
import 'mysql_helper.dart';

class AlertsDatasourceImpl implements AlertsDatasource {
  // Mantenemos un registro en memoria de las alertas pospuestas localmente
  static final Set<String> _snoozedAlertIds = {};

  @override
  Future<List<AlertTask>> getPendingAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? linkedName = prefs.getString('linked_name');
    final String targetName = linkedName ?? 'Carlos'; // Por defecto Carlos

    final result = await MySqlHelper.post('get_tasks');
    if (result is List) {
      final List<AlertTask> list = [];
      for (final item in result) {
        final String id = item['id'].toString();
        final bool isCompleted = item['isCompleted'] as bool? ?? false;
        final String assignee = item['assignee'] as String? ?? '';

        // Filtrar solo las tareas asignadas al usuario activo en el reloj
        if (assignee.toLowerCase() == targetName.toLowerCase() && !isCompleted && !_snoozedAlertIds.contains(id)) {
          list.add(AlertTask(
            id: id,
            title: item['title'] as String? ?? '',
            assignedTo: assignee,
            isDone: isCompleted,
            isSnoozed: false,
          ));
        }
      }
      return list;
    }
    return [];
  }

  @override
  Future<void> markAsDone(String id) async {
    await MySqlHelper.post('update_task_completion', {
      'id': id,
      'is_completed': 1,
    });
  }

  @override
  Future<void> snoozeAlert(String id) async {
    _snoozedAlertIds.add(id);
  }
}
