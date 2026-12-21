import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_planner/core/error/exceptions.dart';
import 'package:study_planner/core/error/failures.dart';
import 'package:study_planner/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:study_planner/features/auth/data/models/user_model.dart';
import 'package:study_planner/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:study_planner/features/auth/domain/entities/app_user.dart';

class _MockAuthRemote extends Mock implements AuthRemoteDataSource {}

const _model = UserModel(
  uid: 'u1',
  email: 'bruno@mail.com',
  displayName: 'bruno',
  emailVerified: false,
);

const _user = AppUser(
  uid: 'u1',
  email: 'bruno@mail.com',
  displayName: 'bruno',
  emailVerified: false,
);

void main() {
  late _MockAuthRemote remote;
  late AuthRepositoryImpl repository;

  setUp(() {
    remote = _MockAuthRemote();
    repository = AuthRepositoryImpl(remote);
  });

  test('login maps the model to the entity', () async {
    when(() => remote.login(email: 'bruno@mail.com', password: 'pw'))
        .thenAnswer((_) async => _model);

    expect(
      await repository.login(email: 'bruno@mail.com', password: 'pw'),
      const Right<Failure, AppUser>(_user),
    );
  });

  test('login keeps the Firebase error code in AuthFailure', () async {
    when(() => remote.login(email: 'a@b.c', password: 'x')).thenThrow(
      const AuthException(code: 'invalid-credential', message: 'bad'),
    );

    expect(
      await repository.login(email: 'a@b.c', password: 'x'),
      const Left<Failure, AppUser>(AuthFailure('bad', code: 'invalid-credential')),
    );
  });

  test('register converts a Firestore error to ServerFailure', () async {
    when(() => remote.register(email: 'a@b.c', password: 'x'))
        .thenThrow(const ServerException('unavailable'));

    expect(
      await repository.register(email: 'a@b.c', password: 'x'),
      const Left<Failure, AppUser>(ServerFailure('unavailable')),
    );
  });

  test('watchAuthState maps users and null', () {
    when(() => remote.watchAuthState())
        .thenAnswer((_) => Stream.fromIterable(const [_model, null]));

    expect(
      repository.watchAuthState(),
      emitsInOrder(const [
        Right<Failure, AppUser?>(_user),
        Right<Failure, AppUser?>(null),
      ]),
    );
  });

  test('getCurrentUser returns null when signed out', () {
    when(() => remote.currentUser).thenReturn(null);

    expect(repository.getCurrentUser(), const Right<Failure, AppUser?>(null));
  });

  test('checkEmailVerified returns the flag', () async {
    when(() => remote.checkEmailVerified()).thenAnswer((_) async => true);

    expect(await repository.checkEmailVerified(), const Right<Failure, bool>(true));
  });

  test('sendEmailVerification converts AuthException', () async {
    when(() => remote.sendEmailVerification()).thenThrow(
      const AuthException(code: 'too-many-requests', message: 'slow'),
    );

    expect(
      await repository.sendEmailVerification(),
      const Left<Failure, Unit>(AuthFailure('slow', code: 'too-many-requests')),
    );
  });

  test('logout returns Right(unit)', () async {
    when(() => remote.logout()).thenAnswer((_) async {});

    expect(await repository.logout(), const Right<Failure, Unit>(unit));
  });
}
