import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/bruno_image.dart';
import '../../../../shared/widgets/wave_header.dart';

/// Shared layout of Login / Create account / Verify email:
/// wave header with back arrow → title + subtitle → [children] → Bruno.
/// Scrolls when the keyboard is open; Bruno sits at the bottom otherwise.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    required this.onBack,
    this.brunoMood = BrunoMood.idle,
    this.brunoReaction,
  });

  final String title;
  final Widget subtitle;
  final List<Widget> children;
  final VoidCallback onBack;
  final BrunoMood brunoMood;
  final BrunoReaction? brunoReaction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WaveHeader(
                  height: AppSizes.authWaveHeight,
                  child: SafeArea(
                    bottom: false,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xs),
                        child: IconButton(
                          tooltip: AppStrings.back,
                          iconSize: AppSizes.iconLg,
                          color: context.palette.cardOnPrimary,
                          icon: const Icon(Icons.arrow_back),
                          onPressed: onBack,
                        ),
                      ),
                    ),
                  ),
                ),
                AppSpacing.gapLg,
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(title, style: textTheme.headlineLarge),
                      AppSpacing.gapXxs,
                      DefaultTextStyle.merge(
                        style: textTheme.bodyLarge?.copyWith(
                          color: context.palette.textSecondary,
                        ),
                        child: subtitle,
                      ),
                      AppSpacing.gapXl,
                      ...children,
                    ],
                  ),
                ),
                const Spacer(),
                AppSpacing.gapLg,
                Center(
                  child: BrunoImage(
                    size: AppSizes.brunoAuth,
                    mood: brunoMood,
                    reaction: brunoReaction,
                  ),
                ),
                const SafeArea(top: false, child: AppSpacing.gapMd),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
