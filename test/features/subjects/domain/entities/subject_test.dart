import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/features/subjects/domain/entities/study_stats.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  group('Subject.progress', () {
    test('is 0 with no tasks', () => expect(makeSubject().progress, 0));

    test('is the average of its tasks', () {
      expect(makeSubject(taskProgress: [0, 50, 100]).progress, 50);
    });

    test('rounds the average', () {
      expect(makeSubject(taskProgress: [10, 0, 0]).progress, 3); // 3.33
      expect(makeSubject(taskProgress: [50, 0, 0, 0, 0, 0]).progress, 8); // 8.33
      expect(makeSubject(taskProgress: [100, 0, 0, 0, 0, 0, 0, 0]).progress, 13); // 12.5
    });
  });

  group('Subject.isCompleted', () {
    test('false with no tasks', () => expect(makeSubject().isCompleted, isFalse));
    test('false if any task is not Done', () {
      expect(makeSubject(taskProgress: [100, 90]).isCompleted, isFalse);
    });
    test('true if all tasks are Done', () {
      expect(makeSubject(taskProgress: [100, 100]).isCompleted, isTrue);
    });
  });

  test('counts tasks and done tasks', () {
    final subject = makeSubject(taskProgress: [100, 40, 100, 0]);
    expect(subject.tasksCount, 4);
    expect(subject.doneTasksCount, 2);
  });

  group('StudyStats.fromSubjects', () {
    test('is all zeros for no subjects', () {
      expect(StudyStats.fromSubjects(const []), StudyStats.empty);
    });

    test('counts done tasks and completed subjects', () {
      final stats = StudyStats.fromSubjects([
        makeSubject(id: 'a', taskProgress: [100, 100]), // completed
        makeSubject(id: 'b', taskProgress: [100, 20, 0]),
        makeSubject(id: 'c'), // no tasks → not completed
      ]);

      expect(
        stats,
        const StudyStats(
          doneTasks: 3,
          totalTasks: 5,
          completedSubjects: 1,
          totalSubjects: 3,
        ),
      );
    });
  });
}
