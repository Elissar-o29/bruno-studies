import 'package:flutter/material.dart';

/// Raw color tokens from the Figma "design system" page.
/// Widgets should read colors from the theme (`Theme.of(context).colorScheme`
/// or `context.palette`), not from here directly.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFFEC407A); // Primary Pink
  static const Color secondary = Color(0xFFF48FB1); // Secondary Pink
  static const Color lightBlue = Color(0xFF81B7D3);

  // Neutrals (light)
  static const Color surface = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFFFF9FB);
  static const Color dark = Color(0xFF141414);
  static const Color gray = Color(0xFF78716C);

  /// Neutral text-field fill on the auth screens (sampled from Figma).
  static const Color fieldGray = Color(0xFFE5E1E2);

  // Feedback
  static const Color success = Color(0xFF81C784);
  static const Color error = Color(0xFFE53935);

  // Dark mode — derived values until the Figma dark screens are provided.
  static const Color darkBackground = Color(0xFF141414);
  static const Color darkSurface = Color(0xFF1F1F1F);
  static const Color darkSurfaceHigh = Color(0xFF2A2A2A);
  static const Color darkText = Color(0xFFF5F5F4);
  static const Color darkGray = Color(0xFFA8A29E);

  static const Color white = Color(0xFFFFFFFF);
}
