import 'package:flutter/material.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';

/// "already have an account? Login" — gray question + pink tappable link.
/// With [onTap] `null` the link is shown but not tappable (e.g. cooldown).
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.question,
    required this.link,
    required this.onTap,
  });

  final String question;
  final String link;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = theme.textTheme.bodyLarge;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          question,
          style: base?.copyWith(color: context.palette.textSecondary),
        ),
        Semantics(
          button: onTap != null,
          child: InkWell(
            onTap: onTap,
            borderRadius: const BorderRadius.all(
              Radius.circular(AppSpacing.xs),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxs,
                vertical: AppSpacing.xs,
              ),
              child: Text(
                link,
                style: base?.copyWith(color: theme.colorScheme.primary),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
