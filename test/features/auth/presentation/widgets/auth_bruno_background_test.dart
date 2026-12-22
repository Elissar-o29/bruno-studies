import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/core/theme/app_colors.dart';
import 'package:study_planner/core/theme/app_palette.dart';
import 'package:study_planner/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:study_planner/shared/widgets/bruno_image.dart';

/// Login, Create account and Verify email all draw Bruno through
/// [AuthScaffold]. Bruno himself is a [FakeBruno] here (paints nothing), so
/// every pixel in his rect must be what's behind him: the screen background,
/// or the pink wave when he sits in the header. Any box, card, Material or
/// shadow wrapped around him would show up as another color.

const _phone = Size(360, 780);
final _boundary = GlobalKey();

ThemeData _theme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return ThemeData(
    brightness: brightness,
    scaffoldBackgroundColor:
        dark ? AppColors.darkBackground : AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
    ).copyWith(primary: AppColors.primary, secondary: AppColors.secondary),
    extensions: [dark ? AppPalette.dark : AppPalette.light],
  );
}

Widget _screen(Brightness brightness, {required double keyboard}) =>
    RepaintBoundary(
      key: _boundary,
      child: MediaQuery(
        data: const MediaQueryData(
          size: _phone,
          padding: EdgeInsets.only(top: 24),
        ).copyWith(viewInsets: EdgeInsets.only(bottom: keyboard)),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: _theme(brightness),
          // Short texts: the test font draws wide squares, and a long title
          // would reach into Bruno's rect beside it.
          home: AuthScaffold(
            title: 'Hi!',
            subtitle: const Text('log in'),
            onBack: () {},
            children: const [SizedBox(height: 200)],
          ),
        ),
      ),
    );

/// Pixels of Bruno's rect that are neither the background nor the wave.
Future<List<String>> _foreignPixels(WidgetTester tester, Brightness b) async {
  final rect = tester.getRect(find.byType(BrunoImage));
  final background = b == Brightness.dark
      ? AppColors.darkBackground
      : AppColors.background;
  final allowed = {background.toARGB32(), AppColors.secondary.toARGB32()};

  final boundary = _boundary.currentContext!.findRenderObject()!
      as RenderRepaintBoundary;
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!;
  });

  final width = _phone.width.toInt();
  final foreign = <String>[];
  // 1 px inset: the wave's anti-aliased edge may touch the rect border.
  for (var y = rect.top.ceil() + 1; y < rect.bottom.floor() - 1; y++) {
    for (var x = rect.left.ceil() + 1; x < rect.right.floor() - 1; x++) {
      final i = (y * width + x) * 4;
      final argb = bytes!.getUint8(i + 3) << 24 |
          bytes.getUint8(i) << 16 |
          bytes.getUint8(i + 1) << 8 |
          bytes.getUint8(i + 2);
      if (!allowed.contains(argb) && !_isWaveEdge(argb, background)) {
        foreign.add('($x,$y)=#${argb.toRadixString(16)}');
      }
    }
  }
  return foreign;
}

/// An anti-aliased pixel of the wave edge: a blend of wave pink and background.
bool _isWaveEdge(int argb, Color background) {
  final wave = AppColors.secondary;
  final channels = [
    ((argb >> 16) & 0xff, wave.r, background.r),
    ((argb >> 8) & 0xff, wave.g, background.g),
    (argb & 0xff, wave.b, background.b),
  ];
  double? t;
  for (final (value, a, b) in channels) {
    final from = b * 255, to = a * 255;
    if ((to - from).abs() < 1) continue;
    final ct = (value - from) / (to - from);
    if (ct < -0.02 || ct > 1.02) return false;
    if (t != null && (ct - t).abs() > 0.05) return false;
    t ??= ct;
  }
  return true;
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
    testWidgets('${brightness.name}, keyboard closed: nothing paints behind '
        'Bruno', (tester) async {
      await tester.pumpWidget(_screen(brightness, keyboard: 0));
      await tester.pumpAndSettle();

      expect(await _foreignPixels(tester, brightness), isEmpty);
    });

    testWidgets('${brightness.name}, keyboard open: nothing paints behind '
        'Bruno beside the title', (tester) async {
      await tester.pumpWidget(_screen(brightness, keyboard: 0));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_screen(brightness, keyboard: 300));
      await tester.pumpAndSettle();

      expect(await _foreignPixels(tester, brightness), isEmpty);
    });
  }

  testWidgets('the check catches a box behind Bruno', (tester) async {
    final previous = BrunoImage.debugBuilder;
    BrunoImage.debugBuilder = (_) => const ColoredBox(color: Color(0xFF282828));
    addTearDown(() => BrunoImage.debugBuilder = previous);

    await tester.pumpWidget(_screen(Brightness.light, keyboard: 0));
    await tester.pumpAndSettle();

    expect(await _foreignPixels(tester, Brightness.light), isNotEmpty);
  });
}
