import 'package:fpdart/fpdart.dart';

import '../../../../core/error/error_handler.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Stream<Either<Failure, AppUser?>> watchAuthState() => guardStream(
        _remote.watchAuthState().map((model) => model?.toEntity()),
      );

  @override
  Either<Failure, AppUser?> getCurrentUser() {
    try {
      return Right(_remote.currentUser?.toEntity());
    } on Exception catch (e) {
      return Left(failureFromException(e));
    }
  }

  @override
  Future<Either<Failure, AppUser>> register({
    required String email,
    required String password,
  }) =>
      guardFuture(() async =>
          (await _remote.register(email: email, password: password))
              .toEntity());

  @override
  Future<Either<Failure, AppUser>> login({
    required String email,
    required String password,
  }) =>
      guardFuture(() async =>
          (await _remote.login(email: email, password: password)).toEntity());

  @override
  Future<Either<Failure, Unit>> logout() => guardFuture(() async {
        await _remote.logout();
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> sendEmailVerification() =>
      guardFuture(() async {
        await _remote.sendEmailVerification();
        return unit;
      });

  @override
  Future<Either<Failure, bool>> checkEmailVerified() =>
      guardFuture(_remote.checkEmailVerified);
}
