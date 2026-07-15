class UserProgress {
  final int currentPoints;
  final int targetPoints;

  UserProgress({
    required this.currentPoints,
    required this.targetPoints,
  });

  UserProgress copyWith({
    int? currentPoints,
    int? targetPoints,
  }) {
    return UserProgress(
      currentPoints: currentPoints ?? this.currentPoints,
      targetPoints: targetPoints ?? this.targetPoints,
    );
  }
}
