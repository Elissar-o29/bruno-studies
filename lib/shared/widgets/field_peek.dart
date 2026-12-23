import 'package:flutter/widgets.dart';

/// Something peeking over a field from behind it (e.g. Bruno on Login /
/// Create account), drawn by [AppTextField] *under* the field box.
///
/// [child] is a [size] × [size] box whose top is [aboveField] above the
/// field box's top edge; the rest of it is hidden behind the field. It sits
/// [right] in from the field's right edge. The field reserves the space above
/// itself, so nothing overlaps what comes before it.
class FieldPeek {
  const FieldPeek({
    required this.child,
    required this.size,
    required this.aboveField,
    required this.right,
  });

  final Widget child;
  final double size;
  final double aboveField;
  final double right;
}
