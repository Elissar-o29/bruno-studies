import 'package:equatable/equatable.dart';

import '../../../tasks/domain/entities/study_task.dart';

/// A subject together with its tasks. The tasks are attached by the
/// repository (they live in the flat `tasks` collection, linked by subjectId).
class Subject extends Equatable {
  const Subject({
    required this.id,
    required this.name,
    required this.createdAt,
    this.tasks = const [],
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final List<StudyTask> tasks;

  int get tasksCount => tasks.length;

  int get doneTasksCount => tasks.where((t) => t.isDone).length;

  /// Average progress of its tasks (0–100), 0 when it has no tasks.
  int get progress {
    if (tasks.isEmpty) return 0;
    final total = tasks.fold<int>(0, (sum, t) => sum + t.progress);
    return (total / tasks.length).round();
  }

  /// Has tasks and all of them are Done.
  bool get isCompleted => tasks.isNotEmpty && tasks.every((t) => t.isDone);

  @override
  List<Object?> get props => [id, name, createdAt, tasks];
}
