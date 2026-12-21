import 'package:equatable/equatable.dart';

/// A failure is the domain-level description of something that went wrong.
/// Repositories convert exceptions into failures; the UI only ever sees these.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Firestore / generic remote errors.
final class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

/// Firebase Auth errors. [code] is the Firebase error code (e.g. `wrong-password`)
/// so the presentation layer can map it to a friendly message.
final class AuthFailure extends Failure {
  const AuthFailure(super.message, {this.code});

  final String? code;

  @override
  List<Object?> get props => [message, code];
}

/// Local storage (shared_preferences) errors.
final class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

/// Local notification scheduling errors.
final class NotificationFailure extends Failure {
  const NotificationFailure(super.message);
}
