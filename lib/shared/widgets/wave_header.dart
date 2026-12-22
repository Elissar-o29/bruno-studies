import 'package:flutter/material.dart';

/// Pink wavy shape at the top of the auth screens (and the big one on
/// Startup). [child] is laid out on top of the shape, full size.
class WaveHeader extends StatelessWidget {
  const WaveHeader({
    super.key,
    required this.height,
    this.waveDepth,
    this.child,
  });

  /// Horizontal position (fraction of the width) of the wave's deepest
  /// point — the roomiest pink spot, used to place Bruno.
  static const double pocketX = 0.34;

  final double height;

  /// Vertical size of the wave at the bottom edge. Defaults to ~60% of height.
  final double? waveDepth;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _WavePainter(
          color: Theme.of(context).colorScheme.secondary,
          depth: waveDepth ?? height * 0.6,
        ),
        child: child,
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter({required this.color, required this.depth});

  final Color color;
  final double depth;

  /// The last painted shape, for [hitTest].
  Path? _path;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final d = depth;
    final leftY = h - 1.1 * d;
    final peakY = h - d;
    final rightY = h - 0.5 * d;

    final path = _path = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, rightY)
      ..cubicTo(0.95 * w, rightY - 0.35 * d, 0.90 * w, peakY, 0.84 * w, peakY)
      ..cubicTo(0.70 * w, peakY, 0.50 * w, h, WaveHeader.pocketX * w, h)
      ..cubicTo(0.22 * w, h, 0.08 * w, leftY + 0.4 * d, 0, leftY)
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  /// Only the pink shape catches taps; content under the transparent part
  /// (e.g. a scrolled form) stays tappable.
  @override
  bool? hitTest(Offset position) => _path?.contains(position) ?? false;

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.color != color || old.depth != depth;
}
