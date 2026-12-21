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

/// Invalid input rejected by a use case before reaching the repository.
/// [message] is one of the codes below; the UI maps it to a friendly string.
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);

  static const String emptySubjectName = 'empty-subject-name';
  static const String emptyTaskTitle = 'empty-task-title';
  static const String emptySubjectId = 'empty-subject-id';
  static const String emptyEmail = 'empty-email';
  static const String emptyPassword = 'empty-password';
}

/// Local notification scheduling errors.
final class NotificationFailure extends Failure {
  const NotificationFailure(super.message);
}
