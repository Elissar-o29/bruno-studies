import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/auth/presentation/cubit/register_cubit.dart';
import '../../features/auth/presentation/cubit/verify_email_cubit.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/startup_page.dart';
import '../../features/auth/presentation/pages/verify_email_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../di/injection_container.dart';
import 'app_routes.dart';
import 'auth_redirect.dart';
import 'router_refresh_stream.dart';

export 'app_routes.dart';

abstract final class AppRouter {
  /// [refresh] must be disposed by the caller together with the router.
  static GoRouter create({
    required AuthCubit authCubit,
    required RouterRefreshStream refresh,
  }) {
    return GoRouter(
      initialLocation: AppRoutes.splash,
      refreshListenable: refresh,
      redirect: (_, state) => authRedirect(
        status: authCubit.state.status,
        location: state.matchedLocation,
      ),
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          builder: (_, _) => const SplashPage(),
        ),
        GoRoute(
          path: AppRoutes.startup,
          builder: (_, _) => const StartupPage(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (_, _) => _provide(() => sl<LoginCubit>(), const LoginPage()),
        ),
        GoRoute(
          path: AppRoutes.register,
          builder: (_, _) =>
              _provide(() => sl<RegisterCubit>(), const RegisterPage()),
        ),
        GoRoute(
          path: AppRoutes.verifyEmail,
          builder: (_, _) =>
              _provide(() => sl<VerifyEmailCubit>(), const VerifyEmailPage()),
        ),
        GoRoute(
          path: AppRoutes.home,
          builder: (_, _) => const HomePage(),
        ),
      ],
    );
  }

  static Widget _provide<C extends StateStreamableSource<Object?>>(
    C Function() create,
    Widget child,
  ) =>
      BlocProvider<C>(create: (_) => create(), child: child);
}
