import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Design tokens that Material's [ColorScheme] has no slot for.
/// Read with `context.palette.lightBlue`, etc. — values switch with the theme.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.lightBlue,
    required this.success,
    required this.textSecondary,
    required this.inputFill,
    required this.fieldFill,
    required this.cardOnPrimary,
  });

  /// Header backgrounds, progress sections, "Done" button.
  final Color lightBlue;

  /// Done state.
  final Color success;

  /// Secondary text, disabled elements.
  final Color textSecondary;

  /// Text field fill (Secondary Pink in the design).
  final Color inputFill;

  /// Neutral text field fill (auth screens): light gray / dark surfaceHigh.
  final Color fieldFill;

  /// Text / icons drawn on top of pink cards.
  final Color cardOnPrimary;

  static const AppPalette light = AppPalette(
    lightBlue: AppColors.lightBlue,
    success: AppColors.success,
    textSecondary: AppColors.gray,
    inputFill: AppColors.secondary,
    fieldFill: AppColors.fieldGray,
    cardOnPrimary: AppColors.white,
  );

  static const AppPalette dark = AppPalette(
    lightBlue: AppColors.lightBlue,
    success: AppColors.success,
    textSecondary: AppColors.darkGray,
    inputFill: AppColors.secondary,
    fieldFill: AppColors.darkSurfaceHigh,
    cardOnPrimary: AppColors.white,
  );

  @override
  AppPalette copyWith({
    Color? lightBlue,
    Color? success,
    Color? textSecondary,
    Color? inputFill,
    Color? fieldFill,
    Color? cardOnPrimary,
  }) {
    return AppPalette(
      lightBlue: lightBlue ?? this.lightBlue,
      success: success ?? this.success,
      textSecondary: textSecondary ?? this.textSecondary,
      inputFill: inputFill ?? this.inputFill,
      fieldFill: fieldFill ?? this.fieldFill,
      cardOnPrimary: cardOnPrimary ?? this.cardOnPrimary,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      lightBlue: Color.lerp(lightBlue, other.lightBlue, t)!,
      success: Color.lerp(success, other.success, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      fieldFill: Color.lerp(fieldFill, other.fieldFill, t)!,
      cardOnPrimary: Color.lerp(cardOnPrimary, other.cardOnPrimary, t)!,
    );
  }
}

extension AppPaletteX on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
