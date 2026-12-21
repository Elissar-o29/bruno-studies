import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_constants.dart';

/// Derived from [StudyTask.progress] — never stored in Firestore.
enum TaskStatus { toDo, inProgress, done }

class StudyTask extends Equatable {
  const StudyTask({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.progress,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  /// Every task belongs to exactly one subject.
  final String subjectId;
  final String title;

  /// 0–100.
  final int progress;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// 0 → To Do, 1–99 → In Progress, 100 → Done.
  TaskStatus get status {
    if (progress <= AppConstants.minProgress) return TaskStatus.toDo;
    if (progress >= AppConstants.maxProgress) return TaskStatus.done;
    return TaskStatus.inProgress;
  }

  bool get isDone => status == TaskStatus.done;

  /// Progress after tapping "+" (clamped to 100).
  int get increasedProgress =>
      clampProgress(progress + AppConstants.progressStep);

  /// Progress after tapping "−" (clamped to 0).
  int get decreasedProgress =>
      clampProgress(progress - AppConstants.progressStep);

  bool get canIncrease => progress < AppConstants.maxProgress;
  bool get canDecrease => progress > AppConstants.minProgress;

  static int clampProgress(int value) =>
      value.clamp(AppConstants.minProgress, AppConstants.maxProgress);

  @override
  List<Object?> get props =>
      [id, subjectId, title, progress, createdAt, updatedAt];
}
