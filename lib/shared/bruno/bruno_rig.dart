import 'bruno_mood.dart';

/// Names inside `assets/rive/bruno.riv` (inspected with the Rive runtime).
abstract final class BrunoRiveSpec {
  static const String artboard = 'Artboard 1';
  static const String stateMachine = 'State Machine 1';
  static const String moodInput = 'mood';
  static const String isPasswordInput = 'isPassword';
  static const String successTrigger = 'success';
  static const String failTrigger = 'fail';

  // Values of the `mood` number input.
  static const double idle = 0;
  static const double studying = 1;
  static const double thinking = 2;
  static const double worried = 3;
}

/// The state machine inputs Bruno needs. The Rive widget implements this;
/// tests use a fake.
abstract interface class BrunoInputs {
  set mood(double value);
  set isPassword(bool value);
  void fireSuccess();
  void fireFail();
}

/// Maps [BrunoMood] onto the state machine inputs, keeping the measured
/// safety rules: `mood = 0` before covering the eyes and before firing
/// success / fail (cover eyes is ignored unless idle; triggers would return
/// to the old mood otherwise).
class BrunoRig {
  BrunoRig(this._inputs);

  final BrunoInputs _inputs;

  /// Sets a lasting mood. Happy / sad play once (see [react]).
  void apply(BrunoMood mood) {
    switch (mood) {
      case BrunoMood.idle:
        _inputs.isPassword = false;
        _inputs.mood = BrunoRiveSpec.idle;
      case BrunoMood.coverEyes:
        _inputs.mood = BrunoRiveSpec.idle;
        _inputs.isPassword = true;
      case BrunoMood.studying:
        _setMood(BrunoRiveSpec.studying);
      case BrunoMood.thinking:
        _setMood(BrunoRiveSpec.thinking);
      case BrunoMood.worried:
        _setMood(BrunoRiveSpec.worried);
      case BrunoMood.happy:
      case BrunoMood.sad:
        react(mood);
    }
  }

  /// Plays happy (`success`) or sad (`fail`) once, from idle.
  void react(BrunoMood mood) {
    assert(mood.isOneShot, 'Only happy and sad can be played once');
    _inputs.isPassword = false;
    _inputs.mood = BrunoRiveSpec.idle;
    if (mood == BrunoMood.happy) {
      _inputs.fireSuccess();
    } else {
      _inputs.fireFail();
    }
  }

  void _setMood(double value) {
    _inputs.isPassword = false;
    _inputs.mood = value;
  }
}
