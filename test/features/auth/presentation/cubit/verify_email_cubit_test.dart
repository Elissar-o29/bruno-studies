import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_planner/core/constants/app_strings.dart';
import 'package:study_planner/core/error/failures.dart';
import 'package:study_planner/core/usecase/usecase.dart';
import 'package:study_planner/features/auth/domain/usecases/check_email_verified.dart';
import 'package:study_planner/features/auth/domain/usecases/send_email_verification.dart';
import 'package:study_planner/features/auth/presentation/cubit/verify_email_cubit.dart';
import 'package:study_planner/features/auth/presentation/cubit/verify_email_state.dart';

class _MockCheck extends Mock implements CheckEmailVerified {}

class _MockSend extends Mock implements SendEmailVerification {}

const _checking = VerifyEmailState(status: VerifyEmailStatus.checking);

void main() {
  late _MockCheck check;
  late _MockSend send;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    check = _MockCheck();
    send = _MockSend();
  });

  VerifyEmailCubit build({int cooldown = 3}) => VerifyEmailCubit(
        checkEmailVerified: check,
        sendEmailVerification: send,
        cooldownSeconds: cooldown,
        tick: const Duration(milliseconds: 5),
      );

  group('verify', () {
    blocTest<VerifyEmailCubit, VerifyEmailState>(
      'checking → verified',
      setUp: () => when(() => check(any())).thenAnswer((_) async => const Right(true)),
      build: build,
      act: (c) => c.verify(),
      expect: () => [
        _checking,
        const VerifyEmailState(status: VerifyEmailStatus.verified),
      ],
    );

    blocTest<VerifyEmailCubit, VerifyEmailState>(
      'checking → idle with "not verified yet" message, then cleared',
      setUp: () => when(() => check(any())).thenAnswer((_) async => const Right(false)),
      build: build,
      act: (c) => c.verify(),
      expect: () => [
        _checking,
        const VerifyEmailState(message: AppStrings.notVerifiedYet, isError: true),
        const VerifyEmailState(),
      ],
    );

    blocTest<VerifyEmailCubit, VerifyEmailState>(
      'failure → friendly error message',
      setUp: () => when(() => check(any())).thenAnswer(
        (_) async => const Left(AuthFailure('raw', code: 'network-request-failed')),
      ),
      build: build,
      act: (c) => c.verify(),
      expect: () => [
        _checking,
        const VerifyEmailState(message: AppStrings.errorNetwork, isError: true),
        const VerifyEmailState(),
      ],
    );
  });

  group('resend', () {
    blocTest<VerifyEmailCubit, VerifyEmailState>(
      'sends, shows a message and counts the cooldown down to 0',
      setUp: () => when(() => send(any())).thenAnswer((_) async => const Right(unit)),
      build: build,
      act: (c) => c.resend(),
      wait: const Duration(milliseconds: 60),
      expect: () => [
        const VerifyEmailState(resendCooldown: 3),
        const VerifyEmailState(resendCooldown: 3, message: AppStrings.verificationEmailSent),
        const VerifyEmailState(resendCooldown: 3),
        const VerifyEmailState(resendCooldown: 2),
        const VerifyEmailState(resendCooldown: 1),
        const VerifyEmailState(),
      ],
    );

    blocTest<VerifyEmailCubit, VerifyEmailState>(
      'does nothing during the cooldown',
      seed: () => const VerifyEmailState(resendCooldown: 10),
      build: build,
      act: (c) => c.resend(),
      expect: () => <VerifyEmailState>[],
      verify: (_) => verifyNever(() => send(any())),
    );
  });
}
