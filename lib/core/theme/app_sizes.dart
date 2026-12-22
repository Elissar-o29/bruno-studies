/// Fixed component sizes measured from the Figma screens (in dp).
abstract final class AppSizes {
  // Buttons
  static const double buttonHeight = 48;
  static const double buttonWidth = 208;

  // Icons
  static const double iconMd = 24;
  static const double iconLg = 28;

  // Bruno — the bear's own height (BrunoImage crops the artboard margins).
  static const double brunoAuth = 120;
  static const double brunoStartup = 145;

  /// Login / Create account: Bruno beside the title while the keyboard is open.
  static const double brunoBesideTitle = 76;

  /// Auth screens: space between Bruno's feet and the bottom safe area.
  static const double brunoAuthBottomGap = 64;

  // Wave headers
  static const double authWaveHeight = 165;

  /// Startup: the pink wave covers this fraction of the screen height.
  static const double startupWaveFraction = 0.68;
  static const double startupWaveDepth = 128;

  // Verify email success card
  static const double successCardWidth = 170;
  static const double successCardHeight = 224;
  static const double successCheckCircle = 72;
}
