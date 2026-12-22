import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/core/constants/app_strings.dart';
import 'package:study_planner/features/auth/presentation/utils/auth_form_fields.dart';

void main() {
  group('error visibility', () {
    test('no error while typing in a field that was never left', () {
      final form = const AuthFormFields.login().changed(AuthField.email, 'bru');
      expect(form.errorFor(AuthField.email), isNull);
    });

    test('error appears when the field is left', () {
      final form = const AuthFormFields.login()
          .changed(AuthField.email, 'bru')
          .left(AuthField.email);
      expect(form.errorFor(AuthField.email), AppStrings.emailInvalid);
    });

    test('leaving an empty field shows "required"', () {
      final form = const AuthFormFields.login().left(AuthField.email);
      expect(form.errorFor(AuthField.email), AppStrings.emailRequired);
    });

    test('after leaving, the error updates live and disappears when fixed', () {
      var form = const AuthFormFields.login()
          .changed(AuthField.email, 'bru')
          .left(AuthField.email);
      form = form.changed(AuthField.email, 'bruno@mail');
      expect(form.errorFor(AuthField.email), AppStrings.emailInvalid);
      form = form.changed(AuthField.email, 'bruno@mail.com');
      expect(form.errorFor(AuthField.email), isNull);
      form = form.changed(AuthField.email, '');
      expect(form.errorFor(AuthField.email), AppStrings.emailRequired);
    });

    test('touchAll shows every error at once', () {
      final form = const AuthFormFields.register().touchAll();
      expect(form.errorFor(AuthField.email), AppStrings.emailRequired);
      expect(form.errorFor(AuthField.password), AppStrings.passwordRequired);
      expect(form.errorFor(AuthField.confirmPassword), isNull); // '' == ''
    });
  });

  group('password rules', () {
    test('login only requires a password', () {
      final form = const AuthFormFields.login()
          .changed(AuthField.password, '1')
          .left(AuthField.password);
      expect(form.errorFor(AuthField.password), isNull);
    });

    test('create account needs 6+ characters', () {
      final form = const AuthFormFields.register()
          .changed(AuthField.password, '12345')
          .left(AuthField.password);
      expect(form.errorFor(AuthField.password), AppStrings.passwordTooShort);
      expect(
        form.changed(AuthField.password, '123456').errorFor(AuthField.password),
        isNull,
      );
    });

    test('confirm password re-checks when the password changes', () {
      var form = const AuthFormFields.register()
          .changed(AuthField.password, 'secret1')
          .changed(AuthField.confirmPassword, 'secret1')
          .left(AuthField.confirmPassword);
      expect(form.errorFor(AuthField.confirmPassword), isNull);

      form = form.changed(AuthField.password, 'secret12');
      expect(form.errorFor(AuthField.confirmPassword), AppStrings.passwordsDontMatch);

      form = form.changed(AuthField.confirmPassword, 'secret12');
      expect(form.errorFor(AuthField.confirmPassword), isNull);
    });
  });

  group('canSubmit (button enabled)', () {
    test('login: disabled until email and password are valid', () {
      var form = const AuthFormFields.login();
      expect(form.canSubmit, isFalse);
      form = form.changed(AuthField.email, 'bruno@mail.com');
      expect(form.canSubmit, isFalse);
      form = form.changed(AuthField.password, 'x');
      expect(form.canSubmit, isTrue);
      form = form.changed(AuthField.email, 'bruno@');
      expect(form.canSubmit, isFalse);
    });

    test('create account: disabled until all three fields are valid', () {
      var form = const AuthFormFields.register()
          .changed(AuthField.email, 'bruno@mail.com')
          .changed(AuthField.password, 'secret1');
      expect(form.canSubmit, isFalse, reason: 'confirm missing');
      form = form.changed(AuthField.confirmPassword, 'secret2');
      expect(form.canSubmit, isFalse, reason: 'confirm differs');
      form = form.changed(AuthField.confirmPassword, 'secret1');
      expect(form.canSubmit, isTrue);
      form = form.changed(AuthField.password, '123');
      expect(form.canSubmit, isFalse, reason: 'password too short again');
    });

    test('does not depend on which fields were touched', () {
      final form = const AuthFormFields.login()
          .changed(AuthField.email, 'bruno@mail.com')
          .changed(AuthField.password, 'x');
      expect(form.isTouched(AuthField.email), isFalse);
      expect(form.canSubmit, isTrue);
    });
  });
}
