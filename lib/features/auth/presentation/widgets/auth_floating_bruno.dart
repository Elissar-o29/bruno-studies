import 'package:flutter/material.dart';

import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/bruno_image.dart';
import '../../../../shared/widgets/wave_header.dart';

/// One Bruno for the whole auth screen, moved between two spots:
/// - keyboard closed (t = 0): big, centered at the bottom of the scroll
///   content — follows scrolling exactly like a normal child;
/// - keyboard open (t = 1): small, inside the deepest part of the wave header.
///
/// It's always the same [BrunoImage], so the Rive animation (cover eyes,
/// sad…) keeps playing while he moves. Nothing in the layout changes size.
class AuthFloatingBruno extends StatelessWidget {
  const AuthFloatingBruno({
    super.key,
    required this.area,
    required this.progress,
    required this.scroll,
    required this.contentChanged,
    required this.mood,
    this.reaction,
  });

  /// Size of the Stack that holds the screen.
  final Size area;

  /// 0 = keyboard closed, 1 = keyboard open (already curved).
  final Animation<double> progress;
  final ScrollController scroll;
  final Listenable contentChanged;
  final BrunoMood mood;
  final BrunoReaction? reaction;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);

    return AnimatedBuilder(
      animation: Listenable.merge([progress, scroll, contentChanged]),
      child: BrunoImage(
        size: AppSizes.brunoAuth,
        mood: mood,
        reaction: reaction,
      ),
      builder: (context, bruno) {
        final position =
            scroll.hasClients && scroll.position.hasContentDimensions
            ? scroll.position
            : null;

        // Bottom of the scroll content, in screen coordinates.
        final contentBottom = position == null
            ? area.height
            : position.maxScrollExtent +
                  position.viewportDimension -
                  position.pixels;

        const big = AppSizes.brunoAuth;
        const small = AppSizes.brunoHeader;
        final atBottom = Rect.fromLTWH(
          (area.width - big) / 2,
          contentBottom - padding.bottom - AppSpacing.md - big,
          big,
          big,
        );
        final inHeader = Rect.fromLTWH(
          area.width * WaveHeader.pocketX - small / 2,
          padding.top + AppSpacing.xs,
          small,
          small,
        );

        return Positioned.fromRect(
          rect: Rect.lerp(atBottom, inHeader, progress.value)!,
          // Hidden for the very first frame, until the content is measured.
          child: Opacity(opacity: position == null ? 0 : 1, child: bruno),
        );
      },
    );
  }
}
