import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import 'credentials_params.dart';

class Register implements UseCase<AppUser, CredentialsParams> {
  const Register(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AppUser>> call(CredentialsParams params) =>
      params.validated().match(
            (failure) async => Left(failure),
            (c) => _repository.register(email: c.email, password: c.password),
          );
}
