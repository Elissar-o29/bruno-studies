import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/core/constants/app_strings.dart';
import 'package:study_planner/core/error/exceptions.dart';
import 'package:study_planner/core/error/failures.dart';
import 'package:study_planner/features/auth/presentation/utils/auth_error_messages.dart';

void main() {
  String msg(Failure f) => authErrorMessage(f);
  AuthFailure auth(String code) => AuthFailure('raw', code: code);

  test('wrong credentials share one message (no account enumeration)', () {
    for (final code in ['invalid-credential', 'wrong-password', 'user-not-found', 'invalid-email']) {
      expect(msg(auth(code)), AppStrings.errorInvalidCredentials, reason: code);
    }
  });

  test('specific auth codes', () {
    expect(msg(auth('email-already-in-use')), AppStrings.errorEmailInUse);
    expect(msg(auth('weak-password')), AppStrings.errorWeakPassword);
    expect(msg(auth('user-disabled')), AppStrings.errorUserDisabled);
    expect(msg(auth('too-many-requests')), AppStrings.errorTooManyRequests);
    expect(msg(auth('network-request-failed')), AppStrings.errorNetwork);
    expect(msg(auth(AuthException.notSignedInCode)), AppStrings.errorNotSignedIn);
    expect(msg(auth('something-new')), AppStrings.errorGeneric);
  });

  test('validation codes', () {
    expect(msg(const ValidationFailure(ValidationFailure.emptyEmail)), AppStrings.emailRequired);
    expect(msg(const ValidationFailure(ValidationFailure.emptyPassword)), AppStrings.passwordRequired);
  });

  test('server failures', () {
    expect(msg(const ServerFailure('[cloud_firestore/unavailable] offline')), AppStrings.errorNetwork);
    expect(msg(const ServerFailure('boom')), AppStrings.errorGeneric);
    expect(msg(const CacheFailure('x')), AppStrings.errorGeneric);
  });
}
