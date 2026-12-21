import '../../../../core/error/firebase_error_mapper.dart';
import '../../../../core/services/user_scope.dart';
import '../../../tasks/data/datasources/tasks_remote_data_source.dart';
import '../../../tasks/data/models/task_model.dart';
import '../models/subject_model.dart';

/// Talks to `users/{uid}/subjects` (and the subject's tasks for batch writes).
abstract interface class SubjectsRemoteDataSource {
  Stream<List<SubjectModel>> watchSubjects();

  Future<void> addSubject({
    required String name,
    required List<String> taskTitles,
  });

  Future<void> deleteSubject(String subjectId);
}

class SubjectsRemoteDataSourceImpl implements SubjectsRemoteDataSource {
  const SubjectsRemoteDataSourceImpl(this._scope);

  final UserScope _scope;

  @override
  Stream<List<SubjectModel>> watchSubjects() => firebaseStream(
        () => _scope.subjects
            .orderBy(SubjectModel.createdAtField)
            .snapshots()
            .map((snap) => snap.docs.map(SubjectModel.fromFirestore).toList()),
      );

  /// One batch: the subject doc + one task doc (progress 0) per title.
  /// Either everything is written or nothing is.
  @override
  Future<void> addSubject({
    required String name,
    required List<String> taskTitles,
  }) =>
      firebaseCall(() {
        final batch = _scope.firestore.batch();
        final subjectRef = _scope.subjects.doc();
        batch.set(subjectRef, SubjectModel.newSubjectFields(name));
        for (final title in taskTitles) {
          batch.set(
            _scope.tasks.doc(),
            TaskModel.newTaskFields(
              subjectId: subjectRef.id,
              title: title,
              progress: 0,
            ),
          );
        }
        return batch.commit();
      });

  /// One batch: the subject doc + every task whose subjectId matches.
  @override
  Future<void> deleteSubject(String subjectId) => firebaseCall(() async {
        final tasks = await _scope.tasks.whereSubject(subjectId).get();
        final batch = _scope.firestore.batch();
        for (final doc in tasks.docs) {
          batch.delete(doc.reference);
        }
        batch.delete(_scope.subjects.doc(subjectId));
        await batch.commit();
      });
}
