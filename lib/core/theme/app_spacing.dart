import 'package:flutter/widgets.dart';

/// Spacing scale: 4 / 8 / 12 / 16 / 24 / 32.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  // Semantic aliases
  static const double screenHorizontal = md;
  static const double cardGap = sm;
  static const double section = lg;

  static const EdgeInsets screenPadding =
      EdgeInsets.symmetric(horizontal: screenHorizontal);

  // Vertical / horizontal gaps for Column / Row children
  static const SizedBox gapXxs = SizedBox(width: xxs, height: xxs);
  static const SizedBox gapXs = SizedBox(width: xs, height: xs);
  static const SizedBox gapSm = SizedBox(width: sm, height: sm);
  static const SizedBox gapMd = SizedBox(width: md, height: md);
  static const SizedBox gapLg = SizedBox(width: lg, height: lg);
  static const SizedBox gapXl = SizedBox(width: xl, height: xl);
}
