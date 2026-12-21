import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';

/// Form-field validators for the auth screens: `null` = valid.
abstract final class AuthValidators {
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return AppStrings.emailRequired;
    if (!_emailPattern.hasMatch(v)) return AppStrings.emailInvalid;
    return null;
  }

  /// Login: only checks that something was typed.
  static String? passwordRequired(String? value) =>
      (value == null || value.isEmpty) ? AppStrings.passwordRequired : null;

  /// Register: also checks the minimum length.
  static String? newPassword(String? value) {
    final required = passwordRequired(value);
    if (required != null) return required;
    if (value!.length < AppConstants.minPasswordLength) {
      return AppStrings.passwordTooShort;
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) =>
      value == original ? null : AppStrings.passwordsDontMatch;
}
