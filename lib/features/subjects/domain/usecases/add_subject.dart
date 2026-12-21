import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/subjects_repository.dart';

/// Adds a subject and its N tasks in one batch write.
/// Names are trimmed; blank task rows are skipped.
class AddSubject implements UseCase<Unit, AddSubjectParams> {
  const AddSubject(this._repository);

  final SubjectsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(AddSubjectParams params) async {
    final name = params.name.trim();
    if (name.isEmpty) {
      return const Left(ValidationFailure(ValidationFailure.emptySubjectName));
    }
    final titles = params.taskTitles
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    return _repository.addSubject(name: name, taskTitles: titles);
  }
}

class AddSubjectParams extends Equatable {
  const AddSubjectParams({required this.name, this.taskTitles = const []});

  final String name;
  final List<String> taskTitles;

  @override
  List<Object?> get props => [name, taskTitles];
}
