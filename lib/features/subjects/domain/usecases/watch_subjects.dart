import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/subject.dart';
import '../repositories/subjects_repository.dart';

class WatchSubjects implements StreamUseCase<List<Subject>, NoParams> {
  const WatchSubjects(this._repository);

  final SubjectsRepository _repository;

  @override
  Stream<Either<Failure, List<Subject>>> call(NoParams params) =>
      _repository.watchSubjects();
}
