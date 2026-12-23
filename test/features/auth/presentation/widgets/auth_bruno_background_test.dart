import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/core/theme/app_colors.dart';
import 'package:study_planner/core/theme/app_palette.dart';
import 'package:study_planner/core/theme/app_sizes.dart';
import 'package:study_planner/core/theme/app_spacing.dart';
import 'package:study_planner/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:study_planner/shared/widgets/app_text_field.dart';
import 'package:study_planner/shared/widgets/bruno_image.dart';

/// Bruno himself is a [FakeBruno] here (paints nothing), so every pixel of
/// his visible part must be the screen background. Any box, card, Material
/// or shadow wrapped around him would show up as another color.
/// - Login / Create account: the part of him above the Email field (the rest
///   is behind the field on purpose).
/// - Verify email: Bruno at the bottom.

const _phone = Size(360, 780);
final _boundary = GlobalKey();

ThemeData _theme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return ThemeData(
    brightness: brightness,
    scaffoldBackgroundColor: dark
        ? AppColors.darkBackground
        : AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
    ).copyWith(primary: AppColors.primary, secondary: AppColors.secondary),
    extensions: [dark ? AppPalette.dark : AppPalette.light],
  );
}

Widget _screen(Brightness brightness, {required bool verify}) =>
    RepaintBoundary(
      key: _boundary,
      child: MediaQuery(
        data: const MediaQueryData(
          size: _phone,
          padding: EdgeInsets.only(top: 24),
        ),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: _theme(brightness),
          // Short texts: the test font draws wide squares.
          home: AuthScaffold(
            title: 'Hi!',
            subtitle: const Text('log in'),
            onBack: () {},
            bottom: verify ? const BrunoImage(size: AppSizes.brunoAuth) : null,
            children: [
              if (!verify)
                const AppTextField(
                  label: 'Email',
                  peek: FieldPeek(
                    child: BrunoImage(size: AppSizes.brunoPeek),
                    size: AppSizes.brunoPeek,
                    aboveField: AppSizes.brunoPeekAboveField,
                    right: AppSpacing.sm,
                  ),
                ),
            ],
          ),
        ),
      ),
    );

/// Pixels of Bruno's visible rect that aren't the screen background.
Future<List<String>> _foreignPixels(WidgetTester tester, Brightness b) async {
  var rect = tester.getRect(find.byType(BrunoImage));
  final field = find.byType(TextField);
  if (field.evaluate().isNotEmpty) {
    rect = Rect.fromLTRB(
      rect.left,
      rect.top,
      rect.right,
      tester.getRect(field).top,
    );
  }
  final background = b == Brightness.dark
      ? AppColors.darkBackground
      : AppColors.background;

  final boundary =
      _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data;
  }))!;

  final width = _phone.width.toInt();
  final foreign = <String>[];
  for (var y = rect.top.ceil(); y < rect.bottom.floor() - 1; y++) {
    for (var x = rect.left.ceil(); x < rect.right.floor(); x++) {
      final i = (y * width + x) * 4;
      final argb =
          bytes.getUint8(i + 3) << 24 |
          bytes.getUint8(i) << 16 |
          bytes.getUint8(i + 1) << 8 |
          bytes.getUint8(i + 2);
      if (argb != background.toARGB32()) {
        foreign.add('($x,$y)=#${argb.toRadixString(16)}');
      }
    }
  }
  return foreign;
}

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

  for (final brightness in Brightness.values) {
    testWidgets('${brightness.name}, Login / Create account: nothing paints '
        'behind Bruno above the Email field', (tester) async {
      await tester.pumpWidget(_screen(brightness, verify: false));
      await tester.pumpAndSettle();

      expect(await _foreignPixels(tester, brightness), isEmpty);
    });

    testWidgets('${brightness.name}, Verify email: nothing paints behind '
        'Bruno', (tester) async {
      await tester.pumpWidget(_screen(brightness, verify: true));
      await tester.pumpAndSettle();

      expect(await _foreignPixels(tester, brightness), isEmpty);
    });
  }

  testWidgets('the check catches a box behind Bruno', (tester) async {
    final previous = BrunoImage.debugBuilder;
    BrunoImage.debugBuilder = (_) => const ColoredBox(color: Color(0xFF282828));
    addTearDown(() => BrunoImage.debugBuilder = previous);

    await tester.pumpWidget(_screen(Brightness.light, verify: false));
    await tester.pumpAndSettle();

    expect(await _foreignPixels(tester, Brightness.light), isNotEmpty);
  });
}
