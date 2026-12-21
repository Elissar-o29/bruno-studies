import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_theme_mode.dart';
import '../repositories/settings_repository.dart';

class SaveThemeMode implements UseCase<Unit, AppThemeMode> {
  const SaveThemeMode(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(AppThemeMode params) =>
      _repository.saveThemeMode(params);
}
