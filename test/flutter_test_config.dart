import 'dart:async';

import 'package:study_planner/shared/widgets/bruno_image.dart';

import 'helpers/fake_bruno.dart';

/// Runs before every test file: widget tests use [FakeBruno] instead of the
/// real Rive file, because loading rive_native crashes the Windows test host
/// (access violation in flutter_tester).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  BrunoImage.debugBuilder = (_) => const FakeBruno();
  await testMain();
}
