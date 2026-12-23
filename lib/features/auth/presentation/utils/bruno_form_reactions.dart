import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/bruno/password_privacy.dart';
import '../../../../shared/widgets/bruno_image.dart';
import '../../../../shared/widgets/field_peek.dart';

/// Bruno behaviour shared by Login and Create account:
/// - peeks from behind the Email field ([brunoPeek])
/// - idle, or cover eyes while a hidden password field is focused
/// - sad (once) every time sign-in / sign-up fails
mixin BrunoFormReactions<T extends StatefulWidget> on State<T> {
  final BrunoEyes brunoEyes = BrunoEyes();
  BrunoReaction? brunoReaction;

  /// Pass to a password field's `onPasswordStateChanged`, with a unique [field].
  ValueChanged<PasswordFieldState> reportPassword(Object field) =>
      (state) => brunoEyes.report(field, state);

  /// Call when the cubit reports a failure.
  void brunoFail() => setState(
    () => brunoReaction = BrunoReaction.next(
      BrunoMood.sad,
      previous: brunoReaction,
    ),
  );

  /// Bruno peeking from behind the Email field, as in the design.
  FieldPeek brunoPeek(BrunoMood mood) => FieldPeek(
    child: BrunoImage(
      size: AppSizes.brunoPeek,
      mood: mood,
      reaction: brunoReaction,
    ),
    size: AppSizes.brunoPeek,
    aboveField: AppSizes.brunoPeekAboveField,
    right: AppSpacing.sm,
  );

  /// Rebuilds [builder] with idle / coverEyes as the eyes state changes.
  Widget withBrunoMood(Widget Function(BrunoMood mood) builder) =>
      ValueListenableBuilder<bool>(
        valueListenable: brunoEyes,
        builder: (_, covered, _) =>
            builder(covered ? BrunoMood.coverEyes : BrunoMood.idle),
      );

  @override
  void dispose() {
    brunoEyes.dispose();
    super.dispose();
  }
}
