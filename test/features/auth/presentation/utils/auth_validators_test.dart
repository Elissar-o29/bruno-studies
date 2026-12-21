import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/core/constants/app_strings.dart';
import 'package:study_planner/features/auth/presentation/utils/auth_validators.dart';

void main() {
  group('email', () {
    test('required', () {
      expect(AuthValidators.email(null), AppStrings.emailRequired);
      expect(AuthValidators.email('  '), AppStrings.emailRequired);
    });
    test('format', () {
      expect(AuthValidators.email('bruno'), AppStrings.emailInvalid);
      expect(AuthValidators.email('bruno@mail'), AppStrings.emailInvalid);
      expect(AuthValidators.email(' bruno@mail.com '), isNull);
    });
  });

  test('passwordRequired', () {
    expect(AuthValidators.passwordRequired(''), AppStrings.passwordRequired);
    expect(AuthValidators.passwordRequired('x'), isNull);
  });

  test('newPassword needs 6+ characters', () {
    expect(AuthValidators.newPassword(''), AppStrings.passwordRequired);
    expect(AuthValidators.newPassword('12345'), AppStrings.passwordTooShort);
    expect(AuthValidators.newPassword('123456'), isNull);
  });

  test('confirmPassword must match', () {
    expect(AuthValidators.confirmPassword('abc', 'abd'), AppStrings.passwordsDontMatch);
    expect(AuthValidators.confirmPassword('abc', 'abc'), isNull);
  });
}
