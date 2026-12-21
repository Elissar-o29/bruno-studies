import 'package:equatable/equatable.dart';

enum AuthFormStatus { idle, loading, success, failure }

/// State of the login / register forms.
class AuthFormState extends Equatable {
  const AuthFormState({this.status = AuthFormStatus.idle, this.errorMessage});

  final AuthFormStatus status;

  /// Friendly message from `AppStrings`, set when [status] is failure.
  final String? errorMessage;

  bool get isLoading => status == AuthFormStatus.loading;

  @override
  List<Object?> get props => [status, errorMessage];
}
