import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/core/theme/app_palette.dart';
import 'package:study_planner/core/theme/app_sizes.dart';
import 'package:study_planner/core/theme/app_spacing.dart';
import 'package:study_planner/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:study_planner/shared/widgets/app_text_field.dart';
import 'package:study_planner/shared/widgets/bruno_image.dart';
import 'package:study_planner/shared/widgets/wave_header.dart';

const _phone = Size(360, 780); // Galaxy S22 in logical pixels
const _formEnd = Key('form-end');

FieldPeek _bruno() => const FieldPeek(
  child: BrunoImage(size: AppSizes.brunoPeek),
  size: AppSizes.brunoPeek,
  aboveField: AppSizes.brunoPeekAboveField,
  right: AppSpacing.sm,
);

Widget _screen({
  double keyboard = 0,
  double formHeight = 200,
  Widget? bottom,
  bool peek = true,
}) => MediaQuery(
  data: const MediaQueryData(
    size: _phone,
    padding: EdgeInsets.only(top: 24),
  ).copyWith(viewInsets: EdgeInsets.only(bottom: keyboard)),
  child: MaterialApp(
    theme: ThemeData(extensions: const [AppPalette.light]),
    home: AuthScaffold(
      title: 'Hi!',
      subtitle: const Text('log in'),
      onBack: () {},
      bottom: bottom,
      children: [
        AppTextField(label: 'Email', peek: peek ? _bruno() : null),
        SizedBox(key: _formEnd, height: formHeight),
      ],
    ),
  ),
);

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = _phone;
    view.devicePixelRatio = 1;
  });

  tearDown(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  testWidgets('the whole screen scrolls as one piece, wave included', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(formHeight: 900));
    final wave = tester.getRect(find.byType(WaveHeader));
    final bruno = tester.getRect(find.byType(BrunoImage));
    expect(wave.top, 0);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -100));
    await tester.pump();

    expect(tester.getRect(find.byType(WaveHeader)).top, wave.top - 100);
    expect(tester.getRect(find.byType(BrunoImage)).top, bruno.top - 100);
  });

  testWidgets('Login / Create account: no space reserved at the bottom', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(formHeight: 900));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
    await tester.pumpAndSettle();

    // Scrolled to the end: only the bottom safe-area gap follows the form.
    expect(
      tester.getRect(find.byKey(_formEnd)).bottom,
      closeTo(_phone.height - AppSpacing.lg, 0.5),
    );
  });

  testWidgets('focusing Email scrolls so Bruno above it is visible too', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(formHeight: 900));
    // Scroll until Bruno's top is off screen but the field is still visible.
    final fieldTop = tester.getRect(find.byType(TextField)).top;
    await tester.drag(
      find.byType(CustomScrollView),
      Offset(0, -(fieldTop - 60)),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(BrunoImage)).top, lessThan(0));

    await tester.pumpWidget(_screen(formHeight: 900, keyboard: 300));
    await tester.showKeyboard(find.byType(TextField));
    await tester.pumpAndSettle();

    expect(
      tester.getRect(find.byType(BrunoImage)).top,
      greaterThanOrEqualTo(0),
    );
    expect(
      tester.getRect(find.byType(TextField)).bottom,
      lessThanOrEqualTo(_phone.height - 300),
    );
  });

  testWidgets('Verify email: Bruno at the bottom of the screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      _screen(
        peek: false,
        formHeight: 50, // content shorter than the screen
        bottom: const BrunoImage(size: AppSizes.brunoAuth),
      ),
    );

    final rect = tester.getRect(find.byType(BrunoImage));
    expect(rect.width, AppSizes.brunoAuth);
    expect(rect.center.dx, closeTo(_phone.width / 2, 0.5));
    expect(
      rect.bottom,
      closeTo(_phone.height - AppSizes.brunoAuthBottomGap, 0.5),
    );
  });
}
