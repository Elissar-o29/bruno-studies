import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/bruno_image.dart';

/// One Bruno for the whole auth screen, moved between two spots:
/// - keyboard closed (t = 0): big, centered at the bottom of the scroll
///   content — follows scrolling exactly like a normal child;
/// - keyboard open (t = 1): a bit smaller, beside the title (right edge,
///   centered on title + subtitle), following the title while the form
///   scrolls but never going above the status bar.
///
/// It's always the same [BrunoImage], so the Rive animation (cover eyes,
/// sad…) keeps playing while he moves. Nothing in the layout changes size.
class AuthFloatingBruno extends StatelessWidget {
  const AuthFloatingBruno({
    super.key,
    required this.area,
    required this.progress,
    required this.scroll,
    required this.contentKey,
    required this.titleKey,
    required this.contentChanged,
    required this.mood,
    this.reaction,
  });

  /// Size of the Stack that holds the screen.
  final Size area;

  /// 0 = keyboard closed, 1 = keyboard open (already curved).
  final Animation<double> progress;
  final ScrollController scroll;

  /// The scroll content (child of the sliver) and the title block inside it.
  final GlobalKey contentKey;
  final GlobalKey titleKey;
  final Listenable contentChanged;
  final BrunoMood mood;
  final BrunoReaction? reaction;

  /// Title block (top, height) inside the scroll content; doesn't depend on
  /// the scroll offset, so it's safe to read from the last layout.
  (double, double)? _titleInContent() {
    final title = titleKey.currentContext?.findRenderObject() as RenderBox?;
    final content = contentKey.currentContext?.findRenderObject() as RenderBox?;
    if (title == null || content == null || !title.hasSize) return null;
    if (!title.attached || !content.attached) return null;
    final top = title.localToGlobal(Offset.zero, ancestor: content).dy;
    return (top, title.size.height);
  }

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
        final pixels = position?.pixels ?? 0;

        // Bottom of the scroll content, in screen coordinates.
        final contentBottom = position == null
            ? area.height
            : position.maxScrollExtent + position.viewportDimension - pixels;

        const big = AppSizes.brunoAuth;
        const small = AppSizes.brunoBesideTitle;
        final atBottom = Rect.fromLTWH(
          (area.width - big) / 2,
          contentBottom - padding.bottom - AppSizes.brunoAuthBottomGap - big,
          big,
          big,
        );

        final title = _titleInContent();
        final besideTitleTop = title == null
            ? padding.top + AppSpacing.xs
            : title.$1 - pixels + (title.$2 - small) / 2;
        final besideTitle = Rect.fromLTWH(
          // xl from the edge (the bear's own side margin adds ~8 more), so he
          // doesn't stick to the screen edge.
          area.width - AppSpacing.xl - small,
          math.max(besideTitleTop, padding.top + AppSpacing.xs),
          small,
          small,
        );

        return Positioned.fromRect(
          rect: Rect.lerp(atBottom, besideTitle, progress.value)!,
          // Hidden for the very first frame, until the content is measured.
          child: Opacity(
            opacity: position == null || title == null ? 0 : 1,
            child: bruno,
          ),
        );
      },
    );
  }
}
