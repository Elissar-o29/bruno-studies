import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/study_task.dart';
import '../repositories/tasks_repository.dart';

class AddTask implements UseCase<Unit, AddTaskParams> {
  const AddTask(this._repository);

  final TasksRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(AddTaskParams params) async {
    final title = params.title.trim();
    if (params.subjectId.isEmpty) {
      return const Left(ValidationFailure(ValidationFailure.emptySubjectId));
    }
    if (title.isEmpty) {
      return const Left(ValidationFailure(ValidationFailure.emptyTaskTitle));
    }
    return _repository.addTask(
      subjectId: params.subjectId,
      title: title,
      progress: StudyTask.clampProgress(params.progress),
    );
  }
}

class AddTaskParams extends Equatable {
  const AddTaskParams({
    required this.subjectId,
    required this.title,
    this.progress = 0,
  });

  final String subjectId;
  final String title;
  final int progress;

  @override
  List<Object?> get props => [subjectId, title, progress];
}
