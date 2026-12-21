import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/bruno_image.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../settings/presentation/widgets/theme_mode_selector.dart';

/// TEMPORARY placeholder (Phase 3) so the auth flow can be tested end to end.
/// Replaced by the real Home in Phase 7.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final name =
        context.select((AuthCubit c) => c.state.user?.displayName) ?? '';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                const BrunoImage(size: AppSizes.brunoAuth, mood: BrunoMood.happy),
                AppSpacing.gapLg,
                Text(AppStrings.hiUser(name), style: textTheme.headlineMedium),
                AppSpacing.gapXs,
                Text(
                  AppStrings.homeComingSoon,
                  style: textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                AppSpacing.gapXl,
                const ThemeModeSelector(),
                AppSpacing.gapXl,
                PrimaryButton(
                  label: AppStrings.logOut,
                  onPressed: () => context.read<AuthCubit>().logout(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
