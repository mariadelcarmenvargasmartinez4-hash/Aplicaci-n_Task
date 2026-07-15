import '../../domain/datasources/progress_datasource.dart';
import '../../domain/entities/user_progress.dart';
import '../../domain/repositories/progress_repository.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  final ProgressDatasource datasource;

  ProgressRepositoryImpl(this.datasource);

  @override
  Future<UserProgress> getProgress() => datasource.getProgress();

  @override
  Future<void> addPoints(int points) => datasource.addPoints(points);
}
