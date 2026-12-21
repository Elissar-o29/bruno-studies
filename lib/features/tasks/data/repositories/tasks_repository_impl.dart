import 'package:fpdart/fpdart.dart';

import '../../../../core/error/error_handler.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/study_task.dart';
import '../../domain/repositories/tasks_repository.dart';
import '../datasources/tasks_remote_data_source.dart';

class TasksRepositoryImpl implements TasksRepository {
  const TasksRepositoryImpl(this._remote);

  final TasksRemoteDataSource _remote;

  @override
  Stream<Either<Failure, List<StudyTask>>> watchTasks() => guardStream(
        _remote.watchTasks().map(
              (models) => models.map((m) => m.toEntity()).toList(),
            ),
      );

  @override
  Future<Either<Failure, Unit>> addTask({
    required String subjectId,
    required String title,
    required int progress,
  }) =>
      guardFuture(() async {
        await _remote.addTask(
          subjectId: subjectId,
          title: title,
          progress: progress,
        );
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> updateTaskProgress({
    required String taskId,
    required int progress,
  }) =>
      guardFuture(() async {
        await _remote.updateTaskProgress(taskId: taskId, progress: progress);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> deleteTask(String taskId) =>
      guardFuture(() async {
        await _remote.deleteTask(taskId);
        return unit;
      });
}
