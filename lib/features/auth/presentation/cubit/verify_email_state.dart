import 'package:equatable/equatable.dart';

enum VerifyEmailStatus { idle, checking, verified }

class VerifyEmailState extends Equatable {
  const VerifyEmailState({
    this.status = VerifyEmailStatus.idle,
    this.resendCooldown = 0,
    this.message,
    this.isError = false,
  });

  final VerifyEmailStatus status;

  /// Seconds left before "resend email" can be tapped again (0 = available).
  final int resendCooldown;

  /// One-off snackbar text; emitted once, then cleared.
  final String? message;
  final bool isError;

  bool get canResend => resendCooldown == 0;

  /// Note: [message] is not carried over — each copy clears it.
  VerifyEmailState copyWith({
    VerifyEmailStatus? status,
    int? resendCooldown,
    String? message,
    bool isError = false,
  }) =>
      VerifyEmailState(
        status: status ?? this.status,
        resendCooldown: resendCooldown ?? this.resendCooldown,
        message: message,
        isError: isError,
      );

  @override
  List<Object?> get props => [status, resendCooldown, message, isError];
}
