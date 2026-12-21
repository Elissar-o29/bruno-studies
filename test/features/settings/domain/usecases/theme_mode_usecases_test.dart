import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_planner/core/error/failures.dart';
import 'package:study_planner/core/usecase/usecase.dart';
import 'package:study_planner/features/settings/domain/entities/app_theme_mode.dart';
import 'package:study_planner/features/settings/domain/repositories/settings_repository.dart';
import 'package:study_planner/features/settings/domain/usecases/get_theme_mode.dart';
import 'package:study_planner/features/settings/domain/usecases/save_theme_mode.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late _MockSettingsRepository repository;

  setUp(() => repository = _MockSettingsRepository());

  group('GetThemeMode', () {
    test('returns the stored mode from the repository', () async {
      when(() => repository.getThemeMode())
          .thenAnswer((_) async => const Right(AppThemeMode.dark));

      final result = await GetThemeMode(repository)(const NoParams());

      expect(result, const Right<Failure, AppThemeMode>(AppThemeMode.dark));
      verify(() => repository.getThemeMode()).called(1);
    });

    test('forwards failures', () async {
      when(() => repository.getThemeMode())
          .thenAnswer((_) async => const Left(CacheFailure('boom')));

      final result = await GetThemeMode(repository)(const NoParams());

      expect(result, const Left<Failure, AppThemeMode>(CacheFailure('boom')));
    });
  });

  group('SaveThemeMode', () {
    test('saves the given mode', () async {
      when(() => repository.saveThemeMode(AppThemeMode.light))
          .thenAnswer((_) async => const Right(unit));

      final result = await SaveThemeMode(repository)(AppThemeMode.light);

      expect(result.isRight(), isTrue);
      verify(() => repository.saveThemeMode(AppThemeMode.light)).called(1);
    });
  });
}
