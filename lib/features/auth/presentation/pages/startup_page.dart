import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/bruno_image.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/wave_header.dart';

class StartupPage extends StatelessWidget {
  const StartupPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final height = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: Column(
        children: [
          WaveHeader(
            height: height * AppSizes.startupWaveFraction,
            waveDepth: AppSizes.startupWaveDepth,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(
                  bottom: AppSizes.startupWaveDepth,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const BrunoImage(size: AppSizes.brunoStartup),
                      AppSpacing.gapXl,
                      Text(
                        AppStrings.appName,
                        style: theme.textTheme.headlineLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Spacer(),
          PrimaryButton(
            label: AppStrings.createAccount,
            onPressed: () => context.push(AppRoutes.register),
          ),
          AppSpacing.gapSm,
          TextButton(
            onPressed: () => context.push(AppRoutes.login),
            child: Text(
              AppStrings.logIn,
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const Spacer(),
          const SafeArea(top: false, child: SizedBox.shrink()),
        ],
      ),
    );
  }
}
