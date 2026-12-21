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
  const _WavePainter({required this.color, required this.depth});

  final Color color;
  final double depth;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final d = depth;
    final leftY = h - 1.1 * d;
    final peakY = h - d;
    final rightY = h - 0.5 * d;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, rightY)
      ..cubicTo(0.95 * w, rightY - 0.35 * d, 0.90 * w, peakY, 0.84 * w, peakY)
      ..cubicTo(0.70 * w, peakY, 0.50 * w, h, 0.34 * w, h)
      ..cubicTo(0.22 * w, h, 0.08 * w, leftY + 0.4 * d, 0, leftY)
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.color != color || old.depth != depth;
}
