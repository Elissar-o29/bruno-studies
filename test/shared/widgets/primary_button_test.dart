import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/core/theme/app_palette.dart';
import 'package:study_planner/shared/widgets/primary_button.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(extensions: const [AppPalette.light]),
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  testWidgets('disabled (onPressed null): dimmed and ignores taps', (tester) async {
    await tester.pumpWidget(
      _wrap(const PrimaryButton(label: 'Login', onPressed: null)),
    );

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.enabled, isFalse);
    await tester.tap(find.text('Login'));
    // Nothing to assert on a null callback beyond "no crash"; the semantics
    // tell screen readers it is disabled.
    expect(
      tester.getSemantics(find.byType(PrimaryButton)),
      matchesSemantics(isButton: true, hasEnabledState: true, label: 'Login'),
    );
  });

  testWidgets('enabled: taps call onPressed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(PrimaryButton(label: 'Login', onPressed: () => taps++)),
    );

    expect(tester.widget<FilledButton>(find.byType(FilledButton)).enabled, isTrue);
    await tester.tap(find.text('Login'));
    expect(taps, 1);
  });

  testWidgets('loading: spinner, taps ignored', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(PrimaryButton(label: 'Login', isLoading: true, onPressed: () => taps++)),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(PrimaryButton), warnIfMissed: false);
    expect(taps, 0);
  });
}
