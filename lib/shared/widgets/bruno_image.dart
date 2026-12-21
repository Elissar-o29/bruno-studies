import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_strings.dart';

enum BrunoMood { reading, happy }

/// Bruno the bear. Shows a soft placeholder until the PNG is in
/// `assets/images/` (see [AppAssets]).
class BrunoImage extends StatelessWidget {
  const BrunoImage({super.key, required this.size, this.mood = BrunoMood.reading});

  final double size;
  final BrunoMood mood;

  String get _asset => switch (mood) {
        BrunoMood.reading => AppAssets.brunoReading,
        BrunoMood.happy => AppAssets.brunoHappy,
      };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppStrings.brunoSemantics,
      image: true,
      child: Image.asset(
        _asset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _Placeholder(size: size),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: scheme.secondary.withValues(alpha: 0.35),
      ),
      child: Icon(
        Icons.menu_book_rounded,
        size: size * 0.45,
        color: scheme.primary,
      ),
    );
  }
}
