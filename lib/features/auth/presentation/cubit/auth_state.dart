import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';

enum AuthStatus {
  /// Waiting for the first auth event (splash).
  unknown,
  unauthenticated,

  /// Signed in, email not verified yet.
  unverified,
  authenticated,
}

class AuthState extends Equatable {
  const AuthState._(this.status, [this.user]);

  const AuthState.unknown() : this._(AuthStatus.unknown);

  const AuthState.unauthenticated() : this._(AuthStatus.unauthenticated);

  factory AuthState.fromUser(AppUser? user) {
    if (user == null) return const AuthState.unauthenticated();
    return AuthState._(
      user.emailVerified ? AuthStatus.authenticated : AuthStatus.unverified,
      user,
    );
  }

  final AuthStatus status;
  final AppUser? user;

  @override
  List<Object?> get props => [status, user];
}
