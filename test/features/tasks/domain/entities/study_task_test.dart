import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/features/tasks/domain/entities/study_task.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  group('status', () {
    test('0 → To Do', () => expect(makeTask(progress: 0).status, TaskStatus.toDo));
    test('1 → In Progress', () => expect(makeTask(progress: 1).status, TaskStatus.inProgress));
    test('99 → In Progress', () => expect(makeTask(progress: 99).status, TaskStatus.inProgress));
    test('100 → Done', () {
      final task = makeTask(progress: 100);
      expect(task.status, TaskStatus.done);
      expect(task.isDone, isTrue);
    });
  });

  group('+ / − steps', () {
    test('step by 10', () {
      final task = makeTask(progress: 40);
      expect(task.increasedProgress, 50);
      expect(task.decreasedProgress, 30);
    });

    test('clamp at 0 and 100', () {
      expect(makeTask(progress: 95).increasedProgress, 100);
      expect(makeTask(progress: 5).decreasedProgress, 0);
      expect(makeTask(progress: 100).canIncrease, isFalse);
      expect(makeTask(progress: 0).canDecrease, isFalse);
      expect(makeTask(progress: 50).canIncrease, isTrue);
      expect(makeTask(progress: 50).canDecrease, isTrue);
    });
  });

  test('clampProgress keeps values in 0–100', () {
    expect(StudyTask.clampProgress(-20), 0);
    expect(StudyTask.clampProgress(150), 100);
    expect(StudyTask.clampProgress(42), 42);
  });
}
