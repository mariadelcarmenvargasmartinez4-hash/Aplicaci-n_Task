class AlertTask {
  final String id;
  final String title;
  final String assignedTo;
  final bool isDone;
  final bool isSnoozed;

  AlertTask({
    required this.id,
    required this.title,
    required this.assignedTo,
    this.isDone = false,
    this.isSnoozed = false,
  });

  AlertTask copyWith({
    String? id,
    String? title,
    String? assignedTo,
    bool? isDone,
    bool? isSnoozed,
  }) {
    return AlertTask(
      id: id ?? this.id,
      title: title ?? this.title,
      assignedTo: assignedTo ?? this.assignedTo,
      isDone: isDone ?? this.isDone,
      isSnoozed: isSnoozed ?? this.isSnoozed,
    );
  }
}
