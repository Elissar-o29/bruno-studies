import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_strings.dart';
import 'core/di/injection_container.dart';
import 'core/router/app_router.dart';
import 'core/router/router_refresh_stream.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';

class BrunoStudiesApp extends StatefulWidget {
  const BrunoStudiesApp({super.key});

  @override
  State<BrunoStudiesApp> createState() => _BrunoStudiesAppState();
}

class _BrunoStudiesAppState extends State<BrunoStudiesApp> {
  late final AuthCubit _authCubit = sl<AuthCubit>()..start();
  late final RouterRefreshStream _refresh =
      RouterRefreshStream(_authCubit.stream);
  late final GoRouter _router =
      AppRouter.create(authCubit: _authCubit, refresh: _refresh);

  @override
  void dispose() {
    _router.dispose();
    _refresh.dispose();
    _authCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(create: (_) => sl<ThemeCubit>()..load()),
        BlocProvider<AuthCubit>.value(value: _authCubit),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) => MaterialApp.router(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          routerConfig: _router,
        ),
      ),
    );
  }
}
