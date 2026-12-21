import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/services/user_scope.dart';
import '../../domain/entities/study_task.dart';

/// Firestore ⇄ [StudyTask] mapping for `users/{uid}/tasks/{taskId}`.
class TaskModel {
  const TaskModel({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.progress,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TaskModel.fromFirestore(DocumentSnapshot<JsonMap> doc) =>
      TaskModel.fromMap(doc.id, doc.data() ?? const {});

  /// [map] may contain `null` timestamps while a server timestamp is still
  /// pending (right after a local write); we fall back to "now".
  factory TaskModel.fromMap(String id, JsonMap map) => TaskModel(
        id: id,
        subjectId: map[_subjectId] as String? ?? '',
        title: map[_title] as String? ?? '',
        progress: StudyTask.clampProgress((map[_progress] as num?)?.toInt() ?? 0),
        createdAt: _toDate(map[_createdAt]),
        updatedAt: _toDate(map[_updatedAt]),
      );

  static const _subjectId = 'subjectId';
  static const _title = 'title';
  static const _progress = 'progress';
  static const _createdAt = 'createdAt';
  static const _updatedAt = 'updatedAt';

  final String id;
  final String subjectId;
  final String title;
  final int progress;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Fields for a brand-new task document (timestamps set by the server).
  static JsonMap newTaskFields({
    required String subjectId,
    required String title,
    required int progress,
  }) =>
      {
        _subjectId: subjectId,
        _title: title,
        _progress: progress,
        _createdAt: FieldValue.serverTimestamp(),
        _updatedAt: FieldValue.serverTimestamp(),
      };

  static JsonMap progressUpdateFields(int progress) => {
        _progress: progress,
        _updatedAt: FieldValue.serverTimestamp(),
      };

  /// Field names used in queries.
  static const String subjectIdField = _subjectId;
  static const String createdAtField = _createdAt;

  StudyTask toEntity() => StudyTask(
        id: id,
        subjectId: subjectId,
        title: title,
        progress: progress,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  static DateTime _toDate(Object? value) =>
      value is Timestamp ? value.toDate() : DateTime.now();
}
