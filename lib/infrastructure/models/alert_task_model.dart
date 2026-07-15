import '../../domain/entities/alert_task.dart';

class AlertTaskModel extends AlertTask {
  AlertTaskModel({
    required super.id,
    required super.title,
    required super.assignedTo,
    super.isDone = false,
    super.isSnoozed = false,
  });

  factory AlertTaskModel.fromJson(Map<String, dynamic> json) => AlertTaskModel(
        id: json['id'] as String,
        title: json['title'] as String,
        assignedTo: json['assignedTo'] as String,
        isDone: (json['isDone'] ?? false) as bool,
        isSnoozed: (json['isSnoozed'] ?? false) as bool,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'assignedTo': assignedTo,
        'isDone': isDone,
        'isSnoozed': isSnoozed,
      };

  static AlertTaskModel fromEntity(AlertTask entity) {
    return AlertTaskModel(
      id: entity.id,
      title: entity.title,
      assignedTo: entity.assignedTo,
      isDone: entity.isDone,
      isSnoozed: entity.isSnoozed,
    );
  }
}
