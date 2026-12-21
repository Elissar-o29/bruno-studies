import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/firebase_error_mapper.dart';
import '../../../../core/services/user_scope.dart';
import '../models/task_model.dart';

/// Talks to `users/{uid}/tasks`. Throws app exceptions, never returns Either.
abstract interface class TasksRemoteDataSource {
  Stream<List<TaskModel>> watchTasks();

  Future<void> addTask({
    required String subjectId,
    required String title,
    required int progress,
  });

  Future<void> updateTaskProgress({
    required String taskId,
    required int progress,
  });

  Future<void> deleteTask(String taskId);
}

class TasksRemoteDataSourceImpl implements TasksRemoteDataSource {
  const TasksRemoteDataSourceImpl(this._scope);

  final UserScope _scope;

  @override
  Stream<List<TaskModel>> watchTasks() => firebaseStream(
        () => _scope.tasks
            .orderBy(TaskModel.createdAtField, descending: true)
            .snapshots()
            .map((snap) => snap.docs.map(TaskModel.fromFirestore).toList()),
      );

  @override
  Future<void> addTask({
    required String subjectId,
    required String title,
    required int progress,
  }) =>
      firebaseCall(
        () => _scope.tasks.add(
          TaskModel.newTaskFields(
            subjectId: subjectId,
            title: title,
            progress: progress,
          ),
        ),
      );

  @override
  Future<void> updateTaskProgress({
    required String taskId,
    required int progress,
  }) =>
      firebaseCall(
        () => _scope.tasks
            .doc(taskId)
            .update(TaskModel.progressUpdateFields(progress)),
      );

  @override
  Future<void> deleteTask(String taskId) =>
      firebaseCall(() => _scope.tasks.doc(taskId).delete());
}

/// Lets other features' data sources reuse the same query shape.
extension TaskQueries on CollectionReference<JsonMap> {
  Query<JsonMap> whereSubject(String subjectId) =>
      where(TaskModel.subjectIdField, isEqualTo: subjectId);
}
