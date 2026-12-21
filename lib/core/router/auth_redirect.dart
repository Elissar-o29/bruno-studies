import '../../features/auth/presentation/cubit/auth_state.dart';
import 'app_routes.dart';

/// Where to send the user for a given auth [status] and current [location].
/// Returns `null` to stay.
///
/// - unknown         → splash (wait for Firebase)
/// - signed out      → startup (login / register allowed)
/// - not verified    → verify email
/// - verified        → home (verify email may stay to show its success card)
String? authRedirect({required AuthStatus status, required String location}) {
  final target = switch (status) {
    AuthStatus.unknown => location == AppRoutes.splash ? null : AppRoutes.splash,
    AuthStatus.unauthenticated =>
      AppRoutes.signedOut.contains(location) ? null : AppRoutes.startup,
    AuthStatus.unverified =>
      location == AppRoutes.verifyEmail ? null : AppRoutes.verifyEmail,
    AuthStatus.authenticated => _isAuthFlow(location) ? AppRoutes.home : null,
  };
  return target == location ? null : target;
}

bool _isAuthFlow(String location) =>
    location == AppRoutes.splash || AppRoutes.signedOut.contains(location);
