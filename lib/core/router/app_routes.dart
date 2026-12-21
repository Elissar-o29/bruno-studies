/// Route paths.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String startup = '/startup';
  static const String login = '/login';
  static const String register = '/register';
  static const String verifyEmail = '/verify-email';
  static const String home = '/home';

  /// Screens a signed-out user may see.
  static const Set<String> signedOut = {startup, login, register};
}
