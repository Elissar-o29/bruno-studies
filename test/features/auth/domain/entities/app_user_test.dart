import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/features/auth/domain/entities/app_user.dart';

void main() {
  group('AppUser.defaultDisplayNameFor', () {
    test('uses the part before @', () {
      expect(AppUser.defaultDisplayNameFor('bruno.bear@mail.com'), 'bruno.bear');
    });

    test('falls back to the whole string when there is no usable @', () {
      expect(AppUser.defaultDisplayNameFor('bruno'), 'bruno');
      expect(AppUser.defaultDisplayNameFor('@mail.com'), '@mail.com');
    });
  });
}
