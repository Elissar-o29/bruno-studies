import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/study_task.dart';
import '../repositories/tasks_repository.dart';

class WatchTasks implements StreamUseCase<List<StudyTask>, NoParams> {
  const WatchTasks(this._repository);

  final TasksRepository _repository;

  @override
  Stream<Either<Failure, List<StudyTask>>> call(NoParams params) =>
      _repository.watchTasks();
}
