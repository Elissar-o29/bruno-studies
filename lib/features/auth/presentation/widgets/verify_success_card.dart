import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';

/// Pink card with a check bubble — "verification success!".
class VerifySuccessCard extends StatelessWidget {
  const VerifySuccessCard({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onPink = context.palette.cardOnPrimary;
    const circle = AppSizes.successCheckCircle;

    return Semantics(
      liveRegion: true,
      label: AppStrings.verifySuccess,
      excludeSemantics: true,
      child: Container(
        width: AppSizes.successCardWidth,
        height: AppSizes.successCardHeight,
        decoration: BoxDecoration(
          color: scheme.primary,
          borderRadius: AppRadius.largeAll,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: circle * 1.2,
              height: circle * 1.45,
              child: Stack(
                children: [
                  _bubble(
                    onPink,
                    size: circle,
                    top: 0,
                    left: circle * 0.15,
                    border: true,
                    child: Icon(
                      Icons.check_rounded,
                      color: onPink,
                      size: circle * 0.6,
                    ),
                  ),
                  _bubble(
                    onPink,
                    size: circle * 0.45,
                    top: circle * 0.6,
                    left: 0,
                  ),
                  _bubble(
                    onPink,
                    size: circle * 0.25,
                    top: circle * 0.8,
                    left: circle * 0.9,
                  ),
                  _bubble(
                    onPink,
                    size: circle * 0.15,
                    top: circle * 1.25,
                    left: circle * 0.5,
                  ),
                ],
              ),
            ),
            AppSpacing.gapMd,
            Text(
              AppStrings.verifySuccess,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: onPink),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _bubble(
    Color color, {
    required double size,
    required double top,
    required double left,
    bool border = false,
    Widget? child,
  }) => Positioned(
    top: top,
    left: left,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.2),
        border: border ? Border.all(color: color.withValues(alpha: 0.6)) : null,
      ),
      child: child,
    ),
  );
}
