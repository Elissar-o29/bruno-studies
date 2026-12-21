import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/subject.dart';

/// Subjects of the signed-in user (`users/{uid}/subjects`).
abstract interface class SubjectsRepository {
  /// Live list of subjects (oldest first), each with its tasks attached.
  Stream<Either<Failure, List<Subject>>> watchSubjects();

  /// Creates the subject and one task (progress 0) per title in one batch.
  Future<Either<Failure, Unit>> addSubject({
    required String name,
    required List<String> taskTitles,
  });

  /// Deletes the subject and all its tasks in one batch.
  Future<Either<Failure, Unit>> deleteSubject(String subjectId);
}
