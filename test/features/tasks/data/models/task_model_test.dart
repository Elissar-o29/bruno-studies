import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/features/tasks/data/models/task_model.dart';
import 'package:study_planner/features/tasks/domain/entities/study_task.dart';

void main() {
  test('fromMap reads every field and maps to the entity', () {
    final created = DateTime(2026, 3, 1);
    final updated = DateTime(2026, 3, 2);

    final model = TaskModel.fromMap('t1', {
      'subjectId': 's1',
      'title': 'Read',
      'progress': 40,
      'createdAt': Timestamp.fromDate(created),
      'updatedAt': Timestamp.fromDate(updated),
    });

    expect(
      model.toEntity(),
      StudyTask(
        id: 't1',
        subjectId: 's1',
        title: 'Read',
        progress: 40,
        createdAt: created,
        updatedAt: updated,
      ),
    );
  });

  test('handles pending timestamps and out-of-range progress', () {
    final before = DateTime.now();
    final model = TaskModel.fromMap('t1', {
      'subjectId': 's1',
      'title': 'Read',
      'progress': 250,
      'createdAt': null,
    });

    expect(model.progress, 100);
    expect(model.createdAt.isBefore(before), isFalse);
  });
}
