import 'package:equatable/equatable.dart';

import 'subject.dart';

/// Header numbers: "completed tasks — X tasks from Y" and
/// "completed Subjects — X subjects from Y".
class StudyStats extends Equatable {
  const StudyStats({
    required this.doneTasks,
    required this.totalTasks,
    required this.completedSubjects,
    required this.totalSubjects,
  });

  factory StudyStats.fromSubjects(List<Subject> subjects) => StudyStats(
        doneTasks: subjects.fold(0, (sum, s) => sum + s.doneTasksCount),
        totalTasks: subjects.fold(0, (sum, s) => sum + s.tasksCount),
        completedSubjects: subjects.where((s) => s.isCompleted).length,
        totalSubjects: subjects.length,
      );

  static const empty = StudyStats(
    doneTasks: 0,
    totalTasks: 0,
    completedSubjects: 0,
    totalSubjects: 0,
  );

  final int doneTasks;
  final int totalTasks;
  final int completedSubjects;
  final int totalSubjects;

  @override
  List<Object?> get props =>
      [doneTasks, totalTasks, completedSubjects, totalSubjects];
}
