/// Where Bruno actually is inside `Artboard 1` (589 × 785).
///
/// The artboard has a lot of empty space around the bear (≈ 40 % of its
/// height, mostly below him), so [BrunoImage] crops to this box: its `size`
/// is the bear's real height. Measured by rendering every mood (idle,
/// studying, thinking, worried, cover eyes, happy, sad) frame by frame and
/// taking the union of the visible pixels (x 111–478, y 125–592), plus a few
/// units of margin so no frame gets cut.
abstract final class BrunoFrame {
  static const double artboardWidth = 589;
  static const double artboardHeight = 785;

  static const double left = 105;
  static const double top = 119;
  static const double right = 484;
  static const double bottom = 598;

  static const double width = right - left;
  static const double height = bottom - top;
}
