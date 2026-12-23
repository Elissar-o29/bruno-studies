import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/wave_header.dart';

/// Shared layout of Login / Create account / Verify email:
/// wave header with back arrow → title + subtitle → [children] → [bottom].
///
/// The whole screen scrolls as one piece (wave included). Login and Create
/// account have Bruno peeking from behind their Email field (see
/// [FieldPeek]); Verify email puts him in [bottom], at the bottom of the
/// screen (or of the content, if it's taller than the screen).
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    required this.onBack,
    this.bottom,
  });

  final String title;
  final Widget subtitle;
  final List<Widget> children;
  final VoidCallback onBack;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottom = this.bottom;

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
                if (bottom != null) ...[
                  AppSpacing.gapLg,
                  Center(child: bottom),
                  const SafeArea(
                    top: false,
                    child: SizedBox(height: AppSizes.brunoAuthBottomGap),
                  ),
                ] else
                  const SafeArea(top: false, child: AppSpacing.gapLg),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
