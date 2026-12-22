import 'package:equatable/equatable.dart';

import 'auth_validators.dart';

enum AuthFormMode { login, register }

enum AuthField { email, password, confirmPassword }

/// Live validation state of the Login / Create account forms (pure Dart).
///
/// - A field shows its error only after the user has left it once
///   ("touched"); from then on the error updates live while typing.
/// - Confirm password is always checked against the current password, so it
///   re-validates when the password changes.
/// - [canSubmit] is true only when every field is valid (button enabled).
class AuthFormFields extends Equatable {
  const AuthFormFields._(this.mode, this._values, this._touched);

  const AuthFormFields.login() : this._(AuthFormMode.login, const {}, const {});

  const AuthFormFields.register()
    : this._(AuthFormMode.register, const {}, const {});

  final AuthFormMode mode;
  final Map<AuthField, String> _values;
  final Set<AuthField> _touched;

  List<AuthField> get fields => switch (mode) {
    AuthFormMode.login => const [AuthField.email, AuthField.password],
    AuthFormMode.register => AuthField.values,
  };

  String valueOf(AuthField field) => _values[field] ?? '';

  bool isTouched(AuthField field) => _touched.contains(field);

  /// The rule for [field], regardless of whether it was touched.
  String? validate(AuthField field) => switch (field) {
    AuthField.email => AuthValidators.email(valueOf(field)),
    AuthField.password =>
      mode == AuthFormMode.login
          ? AuthValidators.passwordRequired(valueOf(field))
          : AuthValidators.newPassword(valueOf(field)),
    AuthField.confirmPassword => AuthValidators.confirmPassword(
      valueOf(field),
      valueOf(AuthField.password),
    ),
  };

  /// What the field should show now: `null` until touched.
  String? errorFor(AuthField field) =>
      isTouched(field) ? validate(field) : null;

  /// Enables the Login / Create button.
  bool get canSubmit => fields.every((f) => validate(f) == null);

  /// The user typed in [field].
  AuthFormFields changed(AuthField field, String value) =>
      AuthFormFields._(mode, {..._values, field: value}, _touched);

  /// The user left [field] (focus lost).
  AuthFormFields left(AuthField field) =>
      AuthFormFields._(mode, _values, {..._touched, field});

  /// Shows every error at once (e.g. keyboard "done" on an invalid form).
  AuthFormFields touchAll() => AuthFormFields._(mode, _values, fields.toSet());

  @override
  List<Object?> get props => [mode, _values, _touched];
}
