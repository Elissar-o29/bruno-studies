import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/tasks_repository.dart';

/// Params: the id of the task to delete.
class DeleteTask implements UseCase<Unit, String> {
  const DeleteTask(this._repository);

  final TasksRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String params) =>
      _repository.deleteTask(params);
}
