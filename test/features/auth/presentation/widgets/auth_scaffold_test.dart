import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/core/theme/app_palette.dart';
import 'package:study_planner/core/theme/app_sizes.dart';
import 'package:study_planner/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:study_planner/shared/widgets/bruno_image.dart';
import 'package:study_planner/shared/widgets/wave_header.dart';

const _phone = Size(360, 780); // Galaxy S22 in logical pixels
const _keyboard = 300.0;

Widget _screen({required double keyboard}) => MediaQuery(
      data: const MediaQueryData(
        size: _phone,
        padding: EdgeInsets.only(top: 24),
      ).copyWith(viewInsets: EdgeInsets.only(bottom: keyboard)),
      child: MaterialApp(
        theme: ThemeData(extensions: const [AppPalette.light]),
        home: AuthScaffold(
          title: 'Welcome Back!',
          subtitle: const Text('login to open the app'),
          onBack: () {},
          children: const [SizedBox(height: 200)],
        ),
      ),
    );

void main() {
  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = _phone;
    view.devicePixelRatio = 1;
  });

  tearDown(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  Rect brunoRect(WidgetTester tester) => tester.getRect(find.byType(BrunoImage));

  testWidgets('keyboard closed: big Bruno centered at the bottom', (tester) async {
    await tester.pumpWidget(_screen(keyboard: 0));
    await tester.pumpAndSettle();

    final rect = brunoRect(tester);
    expect(rect.width, AppSizes.brunoAuth);
    expect(rect.center.dx, closeTo(_phone.width / 2, 0.5));
    expect(rect.bottom, closeTo(_phone.height - 16, 0.5));
  });

  testWidgets('keyboard open: small Bruno inside the wave header', (tester) async {
    await tester.pumpWidget(_screen(keyboard: 0));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_screen(keyboard: _keyboard));
    await tester.pumpAndSettle();

    final rect = brunoRect(tester);
    expect(rect.width, AppSizes.brunoHeader);
    expect(rect.center.dx, closeTo(_phone.width * WaveHeader.pocketX, 0.5));
    expect(rect.top, greaterThanOrEqualTo(24)); // below the status bar
    expect(rect.bottom, lessThanOrEqualTo(AppSizes.authWaveHeight));
  });

  testWidgets('moves smoothly: halfway through it is between both spots', (tester) async {
    await tester.pumpWidget(_screen(keyboard: 0));
    await tester.pumpAndSettle();
    final start = brunoRect(tester);

    await tester.pumpWidget(_screen(keyboard: _keyboard));
    await tester.pump(const Duration(milliseconds: 150));
    final middle = brunoRect(tester);

    expect(middle.width, lessThan(start.width));
    expect(middle.width, greaterThan(AppSizes.brunoHeader));
    expect(middle.top, lessThan(start.top));

    await tester.pumpAndSettle();
    await tester.pumpWidget(_screen(keyboard: 0));
    await tester.pumpAndSettle();
    expect(brunoRect(tester), start, reason: 'back to the same place');
  });
}
