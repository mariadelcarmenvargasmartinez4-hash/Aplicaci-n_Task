import '../entities/user_progress.dart';

abstract class ProgressDatasource {
  Future<UserProgress> getProgress();
  Future<void> addPoints(int points);
}
