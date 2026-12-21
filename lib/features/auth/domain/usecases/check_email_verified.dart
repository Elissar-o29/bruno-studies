import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

/// "Verify" button: reloads the user, returns whether the email is verified.
class CheckEmailVerified implements UseCase<bool, NoParams> {
  const CheckEmailVerified(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, bool>> call(NoParams params) =>
      _repository.checkEmailVerified();
}
