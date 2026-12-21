import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

/// (Re)sends the verification email. The 30 s cooldown is a UI concern.
class SendEmailVerification implements UseCase<Unit, NoParams> {
  const SendEmailVerification(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) =>
      _repository.sendEmailVerification();
}
