import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/shared/bruno/password_privacy.dart';

PasswordFieldState s({required bool focused, required bool obscured}) =>
    PasswordFieldState(focused: focused, obscured: obscured);

void main() {
  group('coversEyes = focused && obscured', () {
    test('focused + hidden → covers', () {
      expect(s(focused: true, obscured: true).coversEyes, isTrue);
    });
    test('focused + shown (eye tapped) → uncovers', () {
      expect(s(focused: true, obscured: false).coversEyes, isFalse);
    });
    test('not focused + hidden → uncovers', () {
      expect(s(focused: false, obscured: true).coversEyes, isFalse);
    });
    test('not focused + shown → uncovers', () {
      expect(s(focused: false, obscured: false).coversEyes, isFalse);
    });
  });

  group('BrunoEyes', () {
    late BrunoEyes eyes;
    setUp(() => eyes = BrunoEyes());
    tearDown(() => eyes.dispose());

    test('starts uncovered', () => expect(eyes.value, isFalse));

    test('focus → show → hide → blur', () {
      eyes.report('pw', s(focused: true, obscured: true));
      expect(eyes.value, isTrue);
      eyes.report('pw', s(focused: true, obscured: false));
      expect(eyes.value, isFalse);
      eyes.report('pw', s(focused: true, obscured: true));
      expect(eyes.value, isTrue);
      eyes.report('pw', s(focused: false, obscured: true));
      expect(eyes.value, isFalse);
    });

    test('moving between two fields follows the focused one, in any event order', () {
      eyes.report('pw', s(focused: true, obscured: true));
      // New field gains focus before the old one reports losing it.
      eyes.report('confirm', s(focused: true, obscured: true));
      eyes.report('pw', s(focused: false, obscured: true));
      expect(eyes.value, isTrue);

      // The focused confirm field is shown → uncovered, even though the
      // other (unfocused) field is still hidden.
      eyes.report('confirm', s(focused: true, obscured: false));
      expect(eyes.value, isFalse);
    });

    test('a shown field keeps Bruno uncovered after moving to a hidden one', () {
      eyes.report('pw', s(focused: true, obscured: false));
      expect(eyes.value, isFalse);
      eyes.report('pw', s(focused: false, obscured: false));
      eyes.report('confirm', s(focused: true, obscured: true));
      expect(eyes.value, isTrue);
    });
  });
}
