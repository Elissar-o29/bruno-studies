import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_planner/core/error/failures.dart';
import 'package:study_planner/core/usecase/usecase.dart';
import 'package:study_planner/features/subjects/domain/entities/subject.dart';
import 'package:study_planner/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:study_planner/features/subjects/domain/usecases/add_subject.dart';
import 'package:study_planner/features/subjects/domain/usecases/delete_subject.dart';
import 'package:study_planner/features/subjects/domain/usecases/watch_subjects.dart';

import '../../../../helpers/fixtures.dart';

class _MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late _MockSubjectsRepository repository;

  setUp(() => repository = _MockSubjectsRepository());

  test('WatchSubjects forwards the repository stream', () {
    final subjects = [makeSubject(taskProgress: [10])];
    when(() => repository.watchSubjects())
        .thenAnswer((_) => Stream.value(Right(subjects)));

    expect(
      WatchSubjects(repository)(const NoParams()),
      emits(Right<Failure, List<Subject>>(subjects)),
    );
  });

  group('AddSubject', () {
    test('trims names and skips blank task rows', () async {
      when(
        () => repository.addSubject(
          name: any(named: 'name'),
          taskTitles: any(named: 'taskTitles'),
        ),
      ).thenAnswer((_) async => const Right(unit));

      final result = await AddSubject(repository)(
        const AddSubjectParams(name: ' Math ', taskTitles: [' Ch 1', '  ', 'Ch 2 ']),
      );

      expect(result.isRight(), isTrue);
      verify(
        () => repository.addSubject(name: 'Math', taskTitles: ['Ch 1', 'Ch 2']),
      ).called(1);
    });

    test('rejects an empty name', () async {
      final result = await AddSubject(repository)(const AddSubjectParams(name: ' '));

      expect(
        result,
        const Left<Failure, Unit>(ValidationFailure(ValidationFailure.emptySubjectName)),
      );
      verifyZeroInteractions(repository);
    });

    test('forwards repository failures', () async {
      when(() => repository.addSubject(name: 'Math', taskTitles: const []))
          .thenAnswer((_) async => const Left(ServerFailure('down')));

      final result = await AddSubject(repository)(const AddSubjectParams(name: 'Math'));

      expect(result, const Left<Failure, Unit>(ServerFailure('down')));
    });
  });

  group('DeleteSubject', () {
    test('deletes by id', () async {
      when(() => repository.deleteSubject('s1')).thenAnswer((_) async => const Right(unit));

      expect((await DeleteSubject(repository)('s1')).isRight(), isTrue);
      verify(() => repository.deleteSubject('s1')).called(1);
    });

    test('forwards failures', () async {
      when(() => repository.deleteSubject('s1'))
          .thenAnswer((_) async => const Left(ServerFailure('down')));

      expect(
        await DeleteSubject(repository)('s1'),
        const Left<Failure, Unit>(ServerFailure('down')),
      );
    });
  });
}
