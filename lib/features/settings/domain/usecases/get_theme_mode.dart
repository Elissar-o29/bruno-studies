import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_theme_mode.dart';
import '../repositories/settings_repository.dart';

class GetThemeMode implements UseCase<AppThemeMode, NoParams> {
  const GetThemeMode(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Either<Failure, AppThemeMode>> call(NoParams params) =>
      _repository.getThemeMode();
}
