import 'package:flutter/widgets.dart';

/// Stands in for the Rive Bruno in widget tests: takes his space, paints
/// nothing (so anything visible in his rect comes from the widgets around him).
class FakeBruno extends StatelessWidget {
  const FakeBruno({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
