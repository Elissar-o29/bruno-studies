import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/core/theme/app_palette.dart';
import 'package:study_planner/shared/widgets/app_text_field.dart';

const _peekKey = Key('peek');
const _aboveKey = Key('above');
const _red = Color(0xFFFF0000);
final _boundary = GlobalKey();

/// An opaque red square as the peeking widget, so the tests can see exactly
/// which parts of it are visible.
Widget _form() => RepaintBoundary(
  key: _boundary,
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(extensions: const [AppPalette.light]),
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(key: _aboveKey, height: 40),
            AppTextField(
              label: 'Email',
              peek: FieldPeek(
                child: const ColoredBox(key: _peekKey, color: _red),
                size: 150,
                aboveField: 110,
                right: 12,
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('peek sits above the field box, right-aligned', (tester) async {
    await tester.pumpWidget(_form());

    final peek = tester.getRect(find.byKey(_peekKey));
    final field = tester.getRect(find.byType(TextField));
    expect(peek.top, field.top - 110);
    expect(peek.right, field.right - 12);
    expect(peek.size, const Size(150, 150));
  });

  testWidgets('the field reserves the space the peek needs above it', (
    tester,
  ) async {
    await tester.pumpWidget(_form());

    final peek = tester.getRect(find.byKey(_peekKey));
    final above = tester.getRect(find.byKey(_aboveKey));
    expect(peek.top, closeTo(above.bottom, 0.5));
    expect(tester.getRect(find.byType(AppTextField)).top, peek.top);
  });

  testWidgets('the field is drawn on top of the peek', (tester) async {
    await tester.pumpWidget(_form());

    final peek = tester.getRect(find.byKey(_peekKey));
    final field = tester.getRect(find.byType(TextField));
    final boundary =
        _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final data = (await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return bytes;
    }))!;
    final width = boundary.size.width.toInt();
    bool isRed(double x, double y) {
      final i = (y.toInt() * width + x.toInt()) * 4;
      return data.getUint8(i) == 255 &&
          data.getUint8(i + 1) == 0 &&
          data.getUint8(i + 2) == 0;
    }

    final x = peek.center.dx;
    expect(isRed(x, field.top - 5), isTrue, reason: 'visible above the field');
    expect(isRed(x, field.top + 5), isFalse, reason: 'hidden behind the field');
    expect(isRed(x, peek.bottom - 2), isFalse);
  });

  testWidgets('taps on the hidden part go to the field', (tester) async {
    await tester.pumpWidget(_form());

    final field = tester.getRect(find.byType(TextField));
    final peek = tester.getRect(find.byKey(_peekKey));
    await tester.tapAt(Offset(peek.center.dx, field.top + 10));
    await tester.pump();

    final editable = tester.state<EditableTextState>(find.byType(EditableText));
    expect(editable.widget.focusNode.hasFocus, isTrue);
  });
}
