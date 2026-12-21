import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/subjects_repository.dart';

/// Params: the subject id. Its tasks are deleted in the same batch.
class DeleteSubject implements UseCase<Unit, String> {
  const DeleteSubject(this._repository);

  final SubjectsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String params) =>
      _repository.deleteSubject(params);
}
