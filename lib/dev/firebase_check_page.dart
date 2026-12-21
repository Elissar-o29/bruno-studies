import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_palette.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/theme_cubit.dart';

/// TEMPORARY (Phase 1): confirms Firebase is initialized and previews the theme.
/// Delete this folder in Phase 3 when the real startup screen exists.
class FirebaseCheckPage extends StatelessWidget {
  const FirebaseCheckPage({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(AppStrings.firebaseConnected, style: textTheme.titleLarge),
            AppSpacing.gapXxs,
            Text(projectId, style: textTheme.bodyMedium),
            AppSpacing.gapLg,
            const _ThemeToggle(),
            AppSpacing.gapLg,
            Text(AppStrings.themePreview, style: textTheme.headlineMedium),
            AppSpacing.gapMd,
            const _Swatches(),
            AppSpacing.gapLg,
            Text(AppStrings.sampleHeading1, style: textTheme.headlineLarge),
            Text(AppStrings.sampleHeading2, style: textTheme.headlineMedium),
            Text(AppStrings.sampleHeading3, style: textTheme.titleLarge),
            Text(AppStrings.sampleBody, style: textTheme.bodyLarge),
            Text(AppStrings.sampleBodySmall, style: textTheme.bodyMedium),
            Text(AppStrings.sampleCaption, style: textTheme.bodySmall),
            AppSpacing.gapLg,
            const TextField(
              decoration: InputDecoration(hintText: AppStrings.sampleFieldHint),
            ),
            AppSpacing.gapMd,
            FilledButton(
              onPressed: () {},
              child: const Text(AppStrings.samplePrimaryButton),
            ),
            AppSpacing.gapXs,
            TextButton(
              onPressed: () {},
              child: const Text(AppStrings.sampleTextButton),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle();

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeCubit>().state;
    return SegmentedButton<ThemeMode>(
      segments: const [
        ButtonSegment(
          value: ThemeMode.light,
          icon: Icon(Icons.light_mode_outlined),
          label: Text(AppStrings.themeLight),
        ),
        ButtonSegment(
          value: ThemeMode.dark,
          icon: Icon(Icons.dark_mode_outlined),
          label: Text(AppStrings.themeDark),
        ),
        ButtonSegment(
          value: ThemeMode.system,
          icon: Icon(Icons.settings_suggest_outlined),
          label: Text(AppStrings.themeSystem),
        ),
      ],
      selected: {mode},
      onSelectionChanged: (s) => context.read<ThemeCubit>().setMode(s.first),
    );
  }
}

class _Swatches extends StatelessWidget {
  const _Swatches();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    final colors = [
      scheme.primary,
      scheme.secondary,
      palette.lightBlue,
      scheme.surface,
      Theme.of(context).scaffoldBackgroundColor,
      scheme.onSurface,
      palette.textSecondary,
      palette.success,
      scheme.error,
    ];
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final c in colors)
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: c,
              borderRadius: AppRadius.smallAll,
              border: Border.all(
                color: AppColors.gray.withValues(alpha: 0.3),
              ),
            ),
          ),
      ],
    );
  }
}
