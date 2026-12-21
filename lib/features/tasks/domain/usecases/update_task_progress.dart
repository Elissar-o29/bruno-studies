import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/study_task.dart';
import '../repositories/tasks_repository.dart';

/// Saves a new progress value (clamped to 0–100). The + / − buttons pass
/// `task.increasedProgress` / `task.decreasedProgress`.
class UpdateTaskProgress implements UseCase<Unit, UpdateTaskProgressParams> {
  const UpdateTaskProgress(this._repository);

  final TasksRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(UpdateTaskProgressParams params) =>
      _repository.updateTaskProgress(
        taskId: params.taskId,
        progress: StudyTask.clampProgress(params.progress),
      );
}

class UpdateTaskProgressParams extends Equatable {
  const UpdateTaskProgressParams({
    required this.taskId,
    required this.progress,
  });

  final String taskId;
  final int progress;

  @override
  List<Object?> get props => [taskId, progress];
}
