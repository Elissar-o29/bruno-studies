import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/core/router/app_routes.dart';
import 'package:study_planner/core/router/auth_redirect.dart';
import 'package:study_planner/features/auth/presentation/cubit/auth_state.dart';

void main() {
  String? go(AuthStatus status, String location) =>
      authRedirect(status: status, location: location);

  group('unknown', () {
    test('stays on splash', () => expect(go(AuthStatus.unknown, AppRoutes.splash), isNull));
    test('anything else → splash', () {
      expect(go(AuthStatus.unknown, AppRoutes.home), AppRoutes.splash);
    });
  });

  group('signed out', () {
    test('may see startup, login and register', () {
      for (final route in AppRoutes.signedOut) {
        expect(go(AuthStatus.unauthenticated, route), isNull, reason: route);
      }
    });
    test('splash / home / verify → startup', () {
      for (final route in [AppRoutes.splash, AppRoutes.home, AppRoutes.verifyEmail]) {
        expect(go(AuthStatus.unauthenticated, route), AppRoutes.startup, reason: route);
      }
    });
  });

  group('not verified', () {
    test('stays on verify email', () {
      expect(go(AuthStatus.unverified, AppRoutes.verifyEmail), isNull);
    });
    test('everything else → verify email', () {
      for (final route in [AppRoutes.splash, AppRoutes.login, AppRoutes.register, AppRoutes.home]) {
        expect(go(AuthStatus.unverified, route), AppRoutes.verifyEmail, reason: route);
      }
    });
  });

  group('verified', () {
    test('auth screens and splash → home', () {
      for (final route in [AppRoutes.splash, ...AppRoutes.signedOut]) {
        expect(go(AuthStatus.authenticated, route), AppRoutes.home, reason: route);
      }
    });
    test('home stays', () => expect(go(AuthStatus.authenticated, AppRoutes.home), isNull));
    test('verify email stays (shows the success card)', () {
      expect(go(AuthStatus.authenticated, AppRoutes.verifyEmail), isNull);
    });
  });
}
