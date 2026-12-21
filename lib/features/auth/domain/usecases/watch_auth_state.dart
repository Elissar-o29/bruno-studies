import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

/// Emits the signed-in user (or `null`) whenever auth state changes.
class WatchAuthState implements StreamUseCase<AppUser?, NoParams> {
  const WatchAuthState(this._repository);

  final AuthRepository _repository;

  @override
  Stream<Either<Failure, AppUser?>> call(NoParams params) =>
      _repository.watchAuthState();
}
