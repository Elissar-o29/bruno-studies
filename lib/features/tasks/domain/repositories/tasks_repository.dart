import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/study_task.dart';

/// All tasks of the signed-in user (`users/{uid}/tasks`).
abstract interface class TasksRepository {
  /// Live list of every task, newest first.
  Stream<Either<Failure, List<StudyTask>>> watchTasks();

  Future<Either<Failure, Unit>> addTask({
    required String subjectId,
    required String title,
    required int progress,
  });

  Future<Either<Failure, Unit>> updateTaskProgress({
    required String taskId,
    required int progress,
  });

  Future<Either<Failure, Unit>> deleteTask(String taskId);
}
