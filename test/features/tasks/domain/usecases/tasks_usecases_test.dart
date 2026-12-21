import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_planner/core/error/failures.dart';
import 'package:study_planner/core/usecase/usecase.dart';
import 'package:study_planner/features/tasks/domain/entities/study_task.dart';
import 'package:study_planner/features/tasks/domain/repositories/tasks_repository.dart';
import 'package:study_planner/features/tasks/domain/usecases/add_task.dart';
import 'package:study_planner/features/tasks/domain/usecases/delete_task.dart';
import 'package:study_planner/features/tasks/domain/usecases/update_task_progress.dart';
import 'package:study_planner/features/tasks/domain/usecases/watch_tasks.dart';

import '../../../../helpers/fixtures.dart';

class _MockTasksRepository extends Mock implements TasksRepository {}

void main() {
  late _MockTasksRepository repository;

  setUp(() => repository = _MockTasksRepository());

  group('WatchTasks', () {
    test('forwards the repository stream', () {
      final tasks = [makeTask()];
      when(() => repository.watchTasks())
          .thenAnswer((_) => Stream.value(Right(tasks)));

      expect(
        WatchTasks(repository)(const NoParams()),
        emits(Right<Failure, List<StudyTask>>(tasks)),
      );
    });
  });

  group('AddTask', () {
    void stubAdd(Either<Failure, Unit> result) => when(
          () => repository.addTask(
            subjectId: any(named: 'subjectId'),
            title: any(named: 'title'),
            progress: any(named: 'progress'),
          ),
        ).thenAnswer((_) async => result);

    test('trims the title, clamps progress and saves', () async {
      stubAdd(const Right(unit));

      final result = await AddTask(repository)(
        const AddTaskParams(subjectId: 's1', title: '  Read ch.1 ', progress: 130),
      );

      expect(result.isRight(), isTrue);
      verify(
        () => repository.addTask(subjectId: 's1', title: 'Read ch.1', progress: 100),
      ).called(1);
    });

    test('rejects an empty title without calling the repository', () async {
      final result = await AddTask(repository)(
        const AddTaskParams(subjectId: 's1', title: '   '),
      );

      expect(
        result,
        const Left<Failure, Unit>(ValidationFailure(ValidationFailure.emptyTaskTitle)),
      );
      verifyZeroInteractions(repository);
    });

    test('rejects a missing subject', () async {
      final result = await AddTask(repository)(
        const AddTaskParams(subjectId: '', title: 'x'),
      );

      expect(
        result,
        const Left<Failure, Unit>(ValidationFailure(ValidationFailure.emptySubjectId)),
      );
      verifyZeroInteractions(repository);
    });

    test('forwards repository failures', () async {
      stubAdd(const Left(ServerFailure('down')));

      final result = await AddTask(repository)(
        const AddTaskParams(subjectId: 's1', title: 'x'),
      );

      expect(result, const Left<Failure, Unit>(ServerFailure('down')));
    });
  });

  group('UpdateTaskProgress', () {
    test('clamps and saves', () async {
      when(() => repository.updateTaskProgress(taskId: 't1', progress: 0))
          .thenAnswer((_) async => const Right(unit));

      final result = await UpdateTaskProgress(repository)(
        const UpdateTaskProgressParams(taskId: 't1', progress: -10),
      );

      expect(result.isRight(), isTrue);
      verify(() => repository.updateTaskProgress(taskId: 't1', progress: 0)).called(1);
    });

    test('forwards failures', () async {
      when(() => repository.updateTaskProgress(taskId: 't1', progress: 50))
          .thenAnswer((_) async => const Left(ServerFailure('down')));

      final result = await UpdateTaskProgress(repository)(
        const UpdateTaskProgressParams(taskId: 't1', progress: 50),
      );

      expect(result, const Left<Failure, Unit>(ServerFailure('down')));
    });
  });

  group('DeleteTask', () {
    test('deletes by id', () async {
      when(() => repository.deleteTask('t1')).thenAnswer((_) async => const Right(unit));

      final result = await DeleteTask(repository)('t1');

      expect(result.isRight(), isTrue);
      verify(() => repository.deleteTask('t1')).called(1);
    });

    test('forwards failures', () async {
      when(() => repository.deleteTask('t1'))
          .thenAnswer((_) async => const Left(ServerFailure('down')));

      expect(await DeleteTask(repository)('t1'), const Left<Failure, Unit>(ServerFailure('down')));
    });
  });
}
