import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/features/subjects/data/models/subject_model.dart';
import 'package:study_planner/features/subjects/domain/entities/subject.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  test('fromMap reads fields and toEntity attaches tasks', () {
    final created = DateTime(2026, 2, 1);
    final model = SubjectModel.fromMap('s1', {
      'name': 'Math',
      'createdAt': Timestamp.fromDate(created),
    });
    final tasks = [makeTask()];

    expect(
      model.toEntity(tasks: tasks),
      Subject(id: 's1', name: 'Math', createdAt: created, tasks: tasks),
    );
  });

  test('pending createdAt falls back to now', () {
    final before = DateTime.now();
    final model = SubjectModel.fromMap('s1', {'name': 'Math'});
    expect(model.createdAt.isBefore(before), isFalse);
  });
}
