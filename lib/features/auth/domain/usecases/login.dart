import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import 'credentials_params.dart';

class Login implements UseCase<AppUser, CredentialsParams> {
  const Login(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AppUser>> call(CredentialsParams params) =>
      params.validated().match(
            (failure) async => Left(failure),
            (c) => _repository.login(email: c.email, password: c.password),
          );
}
