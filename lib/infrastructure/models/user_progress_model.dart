import '../../domain/entities/user_progress.dart';

class UserProgressModel extends UserProgress {
  UserProgressModel({
    required super.currentPoints,
    required super.targetPoints,
  });

  factory UserProgressModel.fromJson(Map<String, dynamic> json) => UserProgressModel(
        currentPoints: json['currentPoints'] as int,
        targetPoints: json['targetPoints'] as int,
      );

  Map<String, dynamic> toJson() => {
        'currentPoints': currentPoints,
        'targetPoints': targetPoints,
      };

  static UserProgressModel fromEntity(UserProgress entity) {
    return UserProgressModel(
      currentPoints: entity.currentPoints,
      targetPoints: entity.targetPoints,
    );
  }
}
