import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';

/// Email + password, shared by [Register] and [Login].
class CredentialsParams extends Equatable {
  const CredentialsParams({required this.email, required this.password});

  final String email;
  final String password;

  /// Trimmed email + untouched password, or a [ValidationFailure] if empty.
  Either<Failure, CredentialsParams> validated() {
    final email = this.email.trim();
    if (email.isEmpty) {
      return const Left(ValidationFailure(ValidationFailure.emptyEmail));
    }
    if (password.isEmpty) {
      return const Left(ValidationFailure(ValidationFailure.emptyPassword));
    }
    return Right(CredentialsParams(email: email, password: password));
  }

  @override
  List<Object?> get props => [email, password];
}
