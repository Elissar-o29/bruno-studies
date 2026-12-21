import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_planner/core/error/exceptions.dart';
import 'package:study_planner/core/error/failures.dart';
import 'package:study_planner/features/tasks/data/datasources/tasks_remote_data_source.dart';
import 'package:study_planner/features/tasks/data/models/task_model.dart';
import 'package:study_planner/features/tasks/data/repositories/tasks_repository_impl.dart';
import 'package:study_planner/features/tasks/domain/entities/study_task.dart';

import '../../../../helpers/fixtures.dart';

class _MockTasksRemote extends Mock implements TasksRemoteDataSource {}

TaskModel _model(String id, int progress) => TaskModel(
      id: id,
      subjectId: 's1',
      title: 'Task',
      progress: progress,
      createdAt: fixedDate,
      updatedAt: fixedDate,
    );

void main() {
  late _MockTasksRemote remote;
  late TasksRepositoryImpl repository;

  setUp(() {
    remote = _MockTasksRemote();
    repository = TasksRepositoryImpl(remote);
  });

  test('watchTasks maps models to entities and errors to failures', () async {
    final controller = StreamController<List<TaskModel>>();
    when(() => remote.watchTasks()).thenAnswer((_) => controller.stream);

    final eventsFuture = repository.watchTasks().toList();
    controller
      ..add([_model('t1', 30)])
      ..addError(const AuthException(code: AuthException.notSignedInCode));
    await controller.close();
    final events = await eventsFuture;

    expect(
      events.first.getOrElse((_) => fail('expected Right')),
      [makeTask(progress: 30)],
    );
    expect(
      events.last,
      const Left<Failure, List<StudyTask>>(
        AuthFailure('Auth error', code: AuthException.notSignedInCode),
      ),
    );
  });

  test('addTask returns Right(unit) on success', () async {
    when(() => remote.addTask(subjectId: 's1', title: 'x', progress: 0))
        .thenAnswer((_) async {});

    final result = await repository.addTask(subjectId: 's1', title: 'x', progress: 0);

    expect(result, const Right<Failure, Unit>(unit));
  });

  test('updateTaskProgress converts ServerException to ServerFailure', () async {
    when(() => remote.updateTaskProgress(taskId: 't1', progress: 10))
        .thenThrow(const ServerException('permission-denied'));

    final result = await repository.updateTaskProgress(taskId: 't1', progress: 10);

    expect(result, const Left<Failure, Unit>(ServerFailure('permission-denied')));
  });

  test('deleteTask converts ServerException to ServerFailure', () async {
    when(() => remote.deleteTask('t1')).thenThrow(const ServerException('down'));

    expect(await repository.deleteTask('t1'), const Left<Failure, Unit>(ServerFailure('down')));
  });
}
