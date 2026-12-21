import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_planner/features/auth/data/models/user_model.dart';
import 'package:study_planner/features/auth/domain/entities/app_user.dart';

class _MockUser extends Mock implements User {}

void main() {
  late _MockUser user;

  setUp(() {
    user = _MockUser();
    when(() => user.uid).thenReturn('u1');
    when(() => user.email).thenReturn('bruno@mail.com');
    when(() => user.emailVerified).thenReturn(true);
  });

  test('maps a Firebase user to the entity', () {
    when(() => user.displayName).thenReturn('Bruno');

    expect(
      UserModel.fromFirebaseUser(user).toEntity(),
      const AppUser(
        uid: 'u1',
        email: 'bruno@mail.com',
        displayName: 'Bruno',
        emailVerified: true,
      ),
    );
  });

  test('uses the email prefix when there is no display name', () {
    when(() => user.displayName).thenReturn(null);

    expect(UserModel.fromFirebaseUser(user).displayName, 'bruno');
  });
}
