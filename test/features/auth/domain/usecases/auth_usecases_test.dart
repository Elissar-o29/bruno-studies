import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_planner/core/error/failures.dart';
import 'package:study_planner/core/usecase/usecase.dart';
import 'package:study_planner/features/auth/domain/entities/app_user.dart';
import 'package:study_planner/features/auth/domain/repositories/auth_repository.dart';
import 'package:study_planner/features/auth/domain/usecases/check_email_verified.dart';
import 'package:study_planner/features/auth/domain/usecases/credentials_params.dart';
import 'package:study_planner/features/auth/domain/usecases/get_current_user.dart';
import 'package:study_planner/features/auth/domain/usecases/login.dart';
import 'package:study_planner/features/auth/domain/usecases/logout.dart';
import 'package:study_planner/features/auth/domain/usecases/register.dart';
import 'package:study_planner/features/auth/domain/usecases/send_email_verification.dart';
import 'package:study_planner/features/auth/domain/usecases/watch_auth_state.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

const _user = AppUser(
  uid: 'u1',
  email: 'bruno@mail.com',
  displayName: 'bruno',
  emailVerified: false,
);

const _wrongPassword = AuthFailure('wrong', code: 'wrong-password');

void main() {
  late _MockAuthRepository repository;

  setUp(() => repository = _MockAuthRepository());

  group('Register', () {
    test('trims the email and registers', () async {
      when(() => repository.register(email: 'bruno@mail.com', password: 'secret1'))
          .thenAnswer((_) async => const Right(_user));

      final result = await Register(repository)(
        const CredentialsParams(email: '  bruno@mail.com ', password: 'secret1'),
      );

      expect(result, const Right<Failure, AppUser>(_user));
    });

    test('rejects an empty email', () async {
      final result = await Register(repository)(
        const CredentialsParams(email: ' ', password: 'secret1'),
      );

      expect(
        result,
        const Left<Failure, AppUser>(ValidationFailure(ValidationFailure.emptyEmail)),
      );
      verifyZeroInteractions(repository);
    });

    test('forwards auth failures', () async {
      when(() => repository.register(email: 'a@b.c', password: 'x'))
          .thenAnswer((_) async => const Left(AuthFailure('in use', code: 'email-already-in-use')));

      final result = await Register(repository)(
        const CredentialsParams(email: 'a@b.c', password: 'x'),
      );

      expect(
        result,
        const Left<Failure, AppUser>(AuthFailure('in use', code: 'email-already-in-use')),
      );
    });
  });

  group('Login', () {
    test('logs in with trimmed email', () async {
      when(() => repository.login(email: 'bruno@mail.com', password: 'pw'))
          .thenAnswer((_) async => const Right(_user));

      final result = await Login(repository)(
        const CredentialsParams(email: 'bruno@mail.com ', password: 'pw'),
      );

      expect(result, const Right<Failure, AppUser>(_user));
    });

    test('rejects an empty password', () async {
      final result = await Login(repository)(
        const CredentialsParams(email: 'bruno@mail.com', password: ''),
      );

      expect(
        result,
        const Left<Failure, AppUser>(ValidationFailure(ValidationFailure.emptyPassword)),
      );
      verifyZeroInteractions(repository);
    });

    test('forwards auth failures', () async {
      when(() => repository.login(email: 'a@b.c', password: 'x'))
          .thenAnswer((_) async => const Left(_wrongPassword));

      final result = await Login(repository)(
        const CredentialsParams(email: 'a@b.c', password: 'x'),
      );

      expect(result, const Left<Failure, AppUser>(_wrongPassword));
    });
  });

  test('WatchAuthState forwards the stream', () {
    when(() => repository.watchAuthState()).thenAnswer(
      (_) => Stream.fromIterable(const [Right(_user), Right(null)]),
    );

    expect(
      WatchAuthState(repository)(const NoParams()),
      emitsInOrder(const [
        Right<Failure, AppUser?>(_user),
        Right<Failure, AppUser?>(null),
      ]),
    );
  });

  test('GetCurrentUser returns the current user', () async {
    when(() => repository.getCurrentUser()).thenReturn(const Right(_user));

    expect(
      await GetCurrentUser(repository)(const NoParams()),
      const Right<Failure, AppUser?>(_user),
    );
  });

  test('Logout calls the repository', () async {
    when(() => repository.logout()).thenAnswer((_) async => const Right(unit));

    expect((await Logout(repository)(const NoParams())).isRight(), isTrue);
    verify(() => repository.logout()).called(1);
  });

  group('SendEmailVerification', () {
    test('success', () async {
      when(() => repository.sendEmailVerification())
          .thenAnswer((_) async => const Right(unit));

      expect((await SendEmailVerification(repository)(const NoParams())).isRight(), isTrue);
    });

    test('forwards too-many-requests', () async {
      const failure = AuthFailure('slow down', code: 'too-many-requests');
      when(() => repository.sendEmailVerification())
          .thenAnswer((_) async => const Left(failure));

      expect(
        await SendEmailVerification(repository)(const NoParams()),
        const Left<Failure, Unit>(failure),
      );
    });
  });

  group('CheckEmailVerified', () {
    test('returns the verified flag', () async {
      when(() => repository.checkEmailVerified())
          .thenAnswer((_) async => const Right(true));

      expect(
        await CheckEmailVerified(repository)(const NoParams()),
        const Right<Failure, bool>(true),
      );
    });

    test('forwards failures', () async {
      when(() => repository.checkEmailVerified())
          .thenAnswer((_) async => const Left(ServerFailure('offline')));

      expect(
        await CheckEmailVerified(repository)(const NoParams()),
        const Left<Failure, bool>(ServerFailure('offline')),
      );
    });
  });
}
