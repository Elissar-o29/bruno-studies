/// Every user-facing string lives here (English for now, easy to localize later).
abstract final class AppStrings {
  static const String appName = 'Bruno Studies';

  // Theme
  static const String themeLight = 'Light';
  static const String themeDark = 'Dark';
  static const String themeSystem = 'System';

  // Common
  static const String back = 'Back';
  static const String showPassword = 'Show password';
  static const String hidePassword = 'Hide password';
  static const String brunoSemantics = 'Bruno the bear reading a book';

  // Startup
  static const String createAccount = 'Create Account';
  static const String logIn = 'Log In';

  // Login
  static const String loginTitle = 'Welcome Back!';
  static const String loginSubtitle = 'login to open the app';
  static const String loginButton = 'Login';
  static const String noAccountQuestion = 'you don’t have an account? ';
  static const String signupLink = 'Signup';

  // Register
  static const String registerTitle = 'Welcome!';
  static const String registerSubtitle = 'create account to join the app';
  static const String registerButton = 'Create';
  static const String haveAccountQuestion = 'already have an account? ';
  static const String loginLink = 'Login';

  // Fields
  static const String emailLabel = 'Email';
  static const String passwordLabel = 'Password';
  static const String confirmPasswordLabel = 'Confirm password';

  // Verify email
  static const String verifyTitle = 'Verify Email';
  static const String verifySentTo = 'We sent a verification link to';
  static const String verifyButton = 'Verify';
  static const String didntGetIt = 'didn’t get it? ';
  static const String resendEmail = 'resend email';
  static String resendIn(int seconds) => 'resend in $seconds sec';
  static const String verifySuccess = 'verification success!';
  static const String continueToApp = 'Continue to the app';
  static const String notVerifiedYet =
      'Your email isn’t verified yet. Open the link we sent, then tap Verify.';
  static const String verificationEmailSent =
      'Verification email sent. Check your inbox (and spam).';

  // Validation
  static const String emailRequired = 'Please enter your email.';
  static const String emailInvalid = 'That doesn’t look like an email address.';
  static const String passwordRequired = 'Please enter your password.';
  static const String passwordTooShort =
      'Password must be at least 6 characters.';
  static const String passwordsDontMatch = 'Passwords don’t match.';

  // Firebase auth errors
  static const String errorInvalidCredentials =
      'Wrong email or password. Please try again.';
  static const String errorEmailInUse =
      'An account with this email already exists. Try logging in.';
  static const String errorWeakPassword =
      'This password is too weak. Use at least 6 characters.';
  static const String errorUserDisabled = 'This account has been disabled.';
  static const String errorTooManyRequests =
      'Too many attempts. Please wait a moment and try again.';
  static const String errorNetwork =
      'No internet connection. Check your network and try again.';
  static const String errorNotSignedIn = 'Your session ended. Please log in again.';
  static const String errorGeneric = 'Something went wrong. Please try again.';

  // Home placeholder (real Home comes in Phase 7)
  static String hiUser(String name) => 'Hi, $name!';
  static const String homeComingSoon = 'Your study planner home is on its way.';
  static const String logOut = 'Log out';
}
