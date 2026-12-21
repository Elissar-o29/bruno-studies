import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/check_email_verified.dart';
import '../../domain/usecases/send_email_verification.dart';
import '../utils/auth_error_messages.dart';
import 'verify_email_state.dart';

class VerifyEmailCubit extends Cubit<VerifyEmailState> {
  VerifyEmailCubit({
    required this._checkEmailVerified,
    required this._sendEmailVerification,
    this.cooldownSeconds = AppConstants.resendEmailCooldownSeconds,
    this.tick = const Duration(seconds: 1),
  }) : super(const VerifyEmailState());

  final CheckEmailVerified _checkEmailVerified;
  final SendEmailVerification _sendEmailVerification;
  final int cooldownSeconds;
  final Duration tick;
  Timer? _timer;

  /// "Verify" button: reload the user and check `emailVerified`.
  Future<void> verify() async {
    if (state.status != VerifyEmailStatus.idle) return;
    emit(state.copyWith(status: VerifyEmailStatus.checking));
    final result = await _checkEmailVerified(const NoParams());
    if (isClosed) return;
    result.match(
      (failure) => _say(authErrorMessage(failure), isError: true),
      (verified) => verified
          ? emit(state.copyWith(status: VerifyEmailStatus.verified))
          : _say(AppStrings.notVerifiedYet, isError: true),
    );
  }

  /// "resend email" link, then a cooldown of [cooldownSeconds].
  Future<void> resend() async {
    if (!state.canResend) return;
    _startCooldown();
    final result = await _sendEmailVerification(const NoParams());
    if (isClosed) return;
    result.match(
      (failure) => _say(authErrorMessage(failure), isError: true),
      (_) => _say(AppStrings.verificationEmailSent),
    );
  }

  /// Emits a one-off message (and leaves "checking"), then clears it.
  void _say(String message, {bool isError = false}) {
    final status = state.status == VerifyEmailStatus.checking
        ? VerifyEmailStatus.idle
        : state.status;
    emit(state.copyWith(status: status, message: message, isError: isError));
    emit(state.copyWith());
  }

  void _startCooldown() {
    _timer?.cancel();
    emit(state.copyWith(resendCooldown: cooldownSeconds));
    _timer = Timer.periodic(tick, (timer) {
      final left = state.resendCooldown - 1;
      if (left <= 0) timer.cancel();
      if (!isClosed) emit(state.copyWith(resendCooldown: left < 0 ? 0 : left));
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
