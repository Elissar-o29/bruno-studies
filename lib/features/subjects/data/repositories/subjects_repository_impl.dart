import 'package:fpdart/fpdart.dart';

import '../../../../core/error/error_handler.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/combine_latest.dart';
import '../../../tasks/data/datasources/tasks_remote_data_source.dart';
import '../../../tasks/data/models/task_model.dart';
import '../../../tasks/domain/entities/study_task.dart';
import '../../domain/entities/subject.dart';
import '../../domain/repositories/subjects_repository.dart';
import '../datasources/subjects_remote_data_source.dart';
import '../models/subject_model.dart';

class SubjectsRepositoryImpl implements SubjectsRepository {
  const SubjectsRepositoryImpl(this._subjects, this._tasks);

  final SubjectsRemoteDataSource _subjects;
  final TasksRemoteDataSource _tasks;

  /// Listens to subjects and tasks together; re-emits whenever either changes,
  /// with each subject's tasks attached.
  @override
  Stream<Either<Failure, List<Subject>>> watchSubjects() => guardStream(
        combineLatest2(
          _subjects.watchSubjects(),
          _tasks.watchTasks(),
          _attachTasks,
        ),
      );

  @override
  Future<Either<Failure, Unit>> addSubject({
    required String name,
    required List<String> taskTitles,
  }) =>
      guardFuture(() async {
        await _subjects.addSubject(name: name, taskTitles: taskTitles);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> deleteSubject(String subjectId) =>
      guardFuture(() async {
        await _subjects.deleteSubject(subjectId);
        return unit;
      });

  static List<Subject> _attachTasks(
    List<SubjectModel> subjects,
    List<TaskModel> tasks,
  ) {
    final bySubject = <String, List<StudyTask>>{};
    for (final task in tasks) {
      (bySubject[task.subjectId] ??= []).add(task.toEntity());
    }
    return [
      for (final s in subjects)
        s.toEntity(tasks: List.unmodifiable(bySubject[s.id] ?? const [])),
    ];
  }
}
