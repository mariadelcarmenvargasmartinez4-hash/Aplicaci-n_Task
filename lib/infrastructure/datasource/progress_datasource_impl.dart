import '../../domain/datasources/progress_datasource.dart';
import '../../domain/entities/user_progress.dart';

class ProgressDatasourceImpl implements ProgressDatasource {
  static UserProgress _progress = UserProgress(currentPoints: 180, targetPoints: 240);

  @override
  Future<UserProgress> getProgress() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _progress;
  }

  @override
  Future<void> addPoints(int points) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _progress = _progress.copyWith(
      currentPoints: _progress.currentPoints + points,
    );
  }
}
