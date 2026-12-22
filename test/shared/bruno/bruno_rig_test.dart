import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/shared/bruno/bruno_mood.dart';
import 'package:study_planner/shared/bruno/bruno_rig.dart';

/// Records every input change, in order.
class _FakeInputs implements BrunoInputs {
  final calls = <String>[];

  @override
  set mood(double value) => calls.add('mood=${value.toInt()}');

  @override
  set isPassword(bool value) => calls.add('isPassword=$value');

  @override
  void fireSuccess() => calls.add('success');

  @override
  void fireFail() => calls.add('fail');
}

void main() {
  late _FakeInputs inputs;
  late BrunoRig rig;

  setUp(() {
    inputs = _FakeInputs();
    rig = BrunoRig(inputs);
  });

  final expected = <BrunoMood, List<String>>{
    BrunoMood.idle: ['isPassword=false', 'mood=0'],
    BrunoMood.studying: ['isPassword=false', 'mood=1'],
    BrunoMood.thinking: ['isPassword=false', 'mood=2'],
    BrunoMood.worried: ['isPassword=false', 'mood=3'],
    // Safety rule: mood = 0 BEFORE isPassword = true.
    BrunoMood.coverEyes: ['mood=0', 'isPassword=true'],
    // Safety rule: mood = 0 BEFORE firing the trigger.
    BrunoMood.happy: ['isPassword=false', 'mood=0', 'success'],
    BrunoMood.sad: ['isPassword=false', 'mood=0', 'fail'],
  };

  for (final entry in expected.entries) {
    test('${entry.key.name} → ${entry.value.join(', ')}', () {
      rig.apply(entry.key);
      expect(inputs.calls, entry.value);
    });
  }

  test('every mood has a mapping', () {
    expect(expected.keys.toSet(), BrunoMood.values.toSet());
  });

  test('react(sad) after thinking resets mood before firing', () {
    rig
      ..apply(BrunoMood.thinking)
      ..react(BrunoMood.sad);
    expect(inputs.calls, [
      'isPassword=false', 'mood=2', //
      'isPassword=false', 'mood=0', 'fail',
    ]);
  });

  test('only happy and sad are one-shot', () {
    expect(
      BrunoMood.values.where((m) => m.isOneShot),
      [BrunoMood.happy, BrunoMood.sad],
    );
  });

  test('BrunoReaction.next gives a new id each time', () {
    final first = BrunoReaction.next(BrunoMood.sad);
    final second = BrunoReaction.next(BrunoMood.sad, previous: first);
    expect(first.id, 1);
    expect(second.id, 2);
    expect(second, isNot(first));
  });
}
