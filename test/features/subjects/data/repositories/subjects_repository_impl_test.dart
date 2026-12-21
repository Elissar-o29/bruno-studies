import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_planner/core/error/exceptions.dart';
import 'package:study_planner/core/error/failures.dart';
import 'package:study_planner/features/subjects/data/datasources/subjects_remote_data_source.dart';
import 'package:study_planner/features/subjects/data/models/subject_model.dart';
import 'package:study_planner/features/subjects/data/repositories/subjects_repository_impl.dart';
import 'package:study_planner/features/subjects/domain/entities/subject.dart';
import 'package:study_planner/features/tasks/data/datasources/tasks_remote_data_source.dart';
import 'package:study_planner/features/tasks/data/models/task_model.dart';

import '../../../../helpers/fixtures.dart';

class _MockSubjectsRemote extends Mock implements SubjectsRemoteDataSource {}

class _MockTasksRemote extends Mock implements TasksRemoteDataSource {}

SubjectModel _subject(String id) =>
    SubjectModel(id: id, name: 'S$id', createdAt: fixedDate);

TaskModel _task(String id, String subjectId, int progress) => TaskModel(
      id: id,
      subjectId: subjectId,
      title: 'Task',
      progress: progress,
      createdAt: fixedDate,
      updatedAt: fixedDate,
    );

void main() {
  late _MockSubjectsRemote subjectsRemote;
  late _MockTasksRemote tasksRemote;
  late SubjectsRepositoryImpl repository;

  setUp(() {
    subjectsRemote = _MockSubjectsRemote();
    tasksRemote = _MockTasksRemote();
    repository = SubjectsRepositoryImpl(subjectsRemote, tasksRemote);
  });

  group('watchSubjects', () {
    test('attaches each subject its own tasks and updates on task changes', () async {
      final subjects = StreamController<List<SubjectModel>>();
      final tasks = StreamController<List<TaskModel>>();
      when(() => subjectsRemote.watchSubjects()).thenAnswer((_) => subjects.stream);
      when(() => tasksRemote.watchTasks()).thenAnswer((_) => tasks.stream);

      final events = <Either<Failure, List<Subject>>>[];
      final sub = repository.watchSubjects().listen(events.add);

      subjects.add([_subject('a'), _subject('b')]);
      tasks.add([_task('t1', 'a', 100), _task('t2', 'b', 20), _task('t3', 'a', 0)]);
      await pumpEventQueue();
      tasks.add([_task('t1', 'a', 100)]);
      await pumpEventQueue();

      final first = events[0].getOrElse((_) => fail('expected Right'));
      expect(first.map((s) => s.tasks.map((t) => t.id).toList()), [
        ['t1', 't3'],
        ['t2'],
      ]);
      expect(first.first.progress, 50);

      final second = events[1].getOrElse((_) => fail('expected Right'));
      expect(second.first.isCompleted, isTrue);
      expect(second.last.tasks, isEmpty);

      await sub.cancel();
    });

    test('turns a stream error into a Left', () async {
      when(() => subjectsRemote.watchSubjects()).thenAnswer(
        (_) => Stream.error(const ServerException('permission-denied')),
      );
      when(() => tasksRemote.watchTasks()).thenAnswer((_) => const Stream.empty());

      expect(
        repository.watchSubjects(),
        emits(const Left<Failure, List<Subject>>(ServerFailure('permission-denied'))),
      );
    });
  });

  test('addSubject passes name and titles to the data source', () async {
    when(() => subjectsRemote.addSubject(name: 'Math', taskTitles: ['a', 'b']))
        .thenAnswer((_) async {});

    final result = await repository.addSubject(name: 'Math', taskTitles: ['a', 'b']);

    expect(result, const Right<Failure, Unit>(unit));
  });

  test('addSubject converts exceptions to failures', () async {
    when(() => subjectsRemote.addSubject(name: 'Math', taskTitles: const []))
        .thenThrow(const ServerException('down'));

    final result = await repository.addSubject(name: 'Math', taskTitles: const []);

    expect(result, const Left<Failure, Unit>(ServerFailure('down')));
  });

  test('deleteSubject converts exceptions to failures', () async {
    when(() => subjectsRemote.deleteSubject('s1')).thenThrow(const ServerException('down'));

    expect(
      await repository.deleteSubject('s1'),
      const Left<Failure, Unit>(ServerFailure('down')),
    );
  });
}
