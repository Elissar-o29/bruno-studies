import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Inter type scale from the design system. Colors are applied by the theme,
/// so these styles carry size / weight / height only.
abstract final class AppTextStyles {
  static TextStyle get h1 =>
      GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w700, height: 1.25);

  static TextStyle get h2 =>
      GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w600, height: 1.3);

  static TextStyle get h3 =>
      GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w500, height: 1.3);

  static TextStyle get body =>
      GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, height: 1.5);

  static TextStyle get bodySmall =>
      GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, height: 1.45);

  static TextStyle get caption =>
      GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, height: 1.35);

  static TextStyle get button =>
      GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, height: 1.25);

  static TextStyle get buttonSmall =>
      GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, height: 1.25);

  /// Maps the design scale onto Material's [TextTheme] so `Theme.of(context)
  /// .textTheme` works everywhere:
  /// headlineLarge=H1, headlineMedium=H2, titleLarge=H3, bodyLarge=Body,
  /// bodyMedium=Body Small, bodySmall=Caption, labelLarge=Button.
  static TextTheme textTheme({
    required Color primaryText,
    required Color secondaryText,
  }) {
    return TextTheme(
      headlineLarge: h1.copyWith(color: primaryText),
      headlineMedium: h2.copyWith(color: primaryText),
      titleLarge: h3.copyWith(color: primaryText),
      titleMedium: button.copyWith(color: primaryText),
      bodyLarge: body.copyWith(color: primaryText),
      bodyMedium: bodySmall.copyWith(color: primaryText),
      bodySmall: caption.copyWith(color: secondaryText),
      labelLarge: button.copyWith(color: primaryText),
      labelMedium: buttonSmall.copyWith(color: primaryText),
      labelSmall: caption.copyWith(color: secondaryText),
    );
  }
}
