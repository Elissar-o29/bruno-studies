import 'package:flutter/widgets.dart';

import '../../../../shared/bruno/bruno_mood.dart';
import '../../../../shared/bruno/password_privacy.dart';

/// Bruno behaviour shared by Login and Create account:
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
