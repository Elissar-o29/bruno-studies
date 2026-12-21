import 'package:study_planner/features/subjects/domain/entities/subject.dart';
import 'package:study_planner/features/tasks/domain/entities/study_task.dart';

final fixedDate = DateTime(2026, 1, 1);

StudyTask makeTask({
  String id = 't1',
  String subjectId = 's1',
  String title = 'Task',
  int progress = 0,
}) =>
    StudyTask(
      id: id,
      subjectId: subjectId,
      title: title,
      progress: progress,
      createdAt: fixedDate,
      updatedAt: fixedDate,
    );

Subject makeSubject({
  String id = 's1',
  String name = 'Math',
  List<int> taskProgress = const [],
}) =>
    Subject(
      id: id,
      name: name,
      createdAt: fixedDate,
      tasks: [
        for (var i = 0; i < taskProgress.length; i++)
          makeTask(id: '$id-t$i', subjectId: id, progress: taskProgress[i]),
      ],
    );
