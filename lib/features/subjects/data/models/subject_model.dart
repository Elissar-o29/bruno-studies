import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/services/user_scope.dart';
import '../../../tasks/domain/entities/study_task.dart';
import '../../domain/entities/subject.dart';

/// Firestore ⇄ [Subject] mapping for `users/{uid}/subjects/{subjectId}`.
class SubjectModel {
  const SubjectModel({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  factory SubjectModel.fromFirestore(DocumentSnapshot<JsonMap> doc) =>
      SubjectModel.fromMap(doc.id, doc.data() ?? const {});

  /// `createdAt` is `null` while the server timestamp is pending → "now".
  factory SubjectModel.fromMap(String id, JsonMap map) {
    final createdAt = map[_createdAt];
    return SubjectModel(
      id: id,
      name: map[_name] as String? ?? '',
      createdAt: createdAt is Timestamp ? createdAt.toDate() : DateTime.now(),
    );
  }

  static const _name = 'name';
  static const _createdAt = 'createdAt';
  static const String createdAtField = _createdAt;

  final String id;
  final String name;
  final DateTime createdAt;

  static JsonMap newSubjectFields(String name) => {
        _name: name,
        _createdAt: FieldValue.serverTimestamp(),
      };

  Subject toEntity({List<StudyTask> tasks = const []}) =>
      Subject(id: id, name: name, createdAt: createdAt, tasks: tasks);
}
