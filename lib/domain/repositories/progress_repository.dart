import '../entities/user_progress.dart';

abstract class ProgressRepository {
  Future<UserProgress> getProgress();
  Future<void> addPoints(int points);
}
