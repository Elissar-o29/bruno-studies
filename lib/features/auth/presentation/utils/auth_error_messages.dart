import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';

/// Turns a [Failure] into a friendly sentence from [AppStrings].
/// Firebase Auth codes: https://firebase.google.com/docs/auth/admin/errors
String authErrorMessage(Failure failure) => switch (failure) {
      AuthFailure(:final code) => _fromAuthCode(code),
      ValidationFailure(:final message) => _fromValidationCode(message),
      ServerFailure(:final message) when _looksOffline(message) =>
        AppStrings.errorNetwork,
      _ => AppStrings.errorGeneric,
    };

String _fromAuthCode(String? code) => switch (code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' ||
      'invalid-email' =>
        AppStrings.errorInvalidCredentials,
      'email-already-in-use' => AppStrings.errorEmailInUse,
      'weak-password' => AppStrings.errorWeakPassword,
      'user-disabled' => AppStrings.errorUserDisabled,
      'too-many-requests' => AppStrings.errorTooManyRequests,
      'network-request-failed' => AppStrings.errorNetwork,
      AuthException.notSignedInCode ||
      'user-token-expired' ||
      'requires-recent-login' =>
        AppStrings.errorNotSignedIn,
      _ => AppStrings.errorGeneric,
    };

String _fromValidationCode(String code) => switch (code) {
      ValidationFailure.emptyEmail => AppStrings.emailRequired,
      ValidationFailure.emptyPassword => AppStrings.passwordRequired,
      _ => AppStrings.errorGeneric,
    };

bool _looksOffline(String message) {
  final m = message.toLowerCase();
  return m.contains('unavailable') || m.contains('network');
}
