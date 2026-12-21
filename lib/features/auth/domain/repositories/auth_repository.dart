import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/app_user.dart';

abstract interface class AuthRepository {
  /// Emits the current user (or `null` when signed out) on every change,
  /// including sign-in, sign-out and a reload that updates `emailVerified`.
  Stream<Either<Failure, AppUser?>> watchAuthState();

  /// The signed-in user right now, or `null`.
  Either<Failure, AppUser?> getCurrentUser();

  /// Creates the account, saves `users/{uid}` and sends the verification email.
  Future<Either<Failure, AppUser>> register({
    required String email,
    required String password,
  });

  Future<Either<Failure, AppUser>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, Unit>> logout();

  Future<Either<Failure, Unit>> sendEmailVerification();

  /// Reloads the user from Firebase and returns its `emailVerified` flag.
  Future<Either<Failure, bool>> checkEmailVerified();
}
