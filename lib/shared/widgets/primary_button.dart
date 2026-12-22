import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_sizes.dart';

/// Pink pill button with a soft shadow. With [onPressed] `null` it is disabled:
/// dimmed pink, no shadow (e.g. until a form is valid).
/// While [isLoading] it shows a spinner
/// and ignores taps (keeping its color, like the Figma loading state);
/// [isSuccess] shows a check mark.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isSuccess = false,
    this.width = AppSizes.buttonWidth,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isSuccess;

  /// `null` → as wide as the parent allows.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onPink = context.palette.cardOnPrimary;
    final busy = isLoading || isSuccess;
    final enabled = onPressed != null || busy;

    final Widget content;
    if (isLoading) {
      content = SizedBox.square(
        dimension: AppSizes.iconMd,
        child: CircularProgressIndicator(
          strokeWidth: 3,
          color: scheme.secondary,
        ),
      );
    } else if (isSuccess) {
      content = Icon(Icons.check_rounded, color: onPink, size: AppSizes.iconLg);
    } else {
      content = Text(label);
    }

    return Semantics(
      button: true,
      label: label,
      enabled: enabled,
      excludeSemantics: busy,
      child: Container(
        width: width,
        height: AppSizes.buttonHeight,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(
            Radius.circular(AppSizes.buttonHeight / 2),
          ),
          boxShadow: [
            if (enabled)
              BoxShadow(
                color: scheme.shadow.withValues(alpha: 0.25),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: AbsorbPointer(
          absorbing: busy,
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
              padding: EdgeInsets.zero,
              disabledBackgroundColor: scheme.primary.withValues(alpha: 0.4),
              disabledForegroundColor: onPink.withValues(alpha: 0.85),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
