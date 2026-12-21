import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_planner/core/constants/app_strings.dart';
import 'package:study_planner/core/error/failures.dart';
import 'package:study_planner/features/auth/domain/entities/app_user.dart';
import 'package:study_planner/features/auth/domain/usecases/credentials_params.dart';
import 'package:study_planner/features/auth/domain/usecases/login.dart';
import 'package:study_planner/features/auth/domain/usecases/register.dart';
import 'package:study_planner/features/auth/presentation/cubit/auth_form_state.dart';
import 'package:study_planner/features/auth/presentation/cubit/login_cubit.dart';
import 'package:study_planner/features/auth/presentation/cubit/register_cubit.dart';

class _MockLogin extends Mock implements Login {}

class _MockRegister extends Mock implements Register {}

const _user = AppUser(uid: 'u', email: 'a@b.c', displayName: 'a', emailVerified: false);
const _params = CredentialsParams(email: 'a@b.c', password: 'secret1');
const _loading = AuthFormState(status: AuthFormStatus.loading);

void main() {
  late _MockLogin login;
  late _MockRegister register;

  setUp(() {
    login = _MockLogin();
    register = _MockRegister();
  });

  group('LoginCubit', () {
    blocTest<LoginCubit, AuthFormState>(
      'loading → success',
      setUp: () => when(() => login(_params)).thenAnswer((_) async => const Right(_user)),
      build: () => LoginCubit(login),
      act: (c) => c.submit(email: 'a@b.c', password: 'secret1'),
      expect: () => [_loading, const AuthFormState(status: AuthFormStatus.success)],
    );

    blocTest<LoginCubit, AuthFormState>(
      'loading → failure with a friendly message',
      setUp: () => when(() => login(_params)).thenAnswer(
        (_) async => const Left(AuthFailure('raw', code: 'invalid-credential')),
      ),
      build: () => LoginCubit(login),
      act: (c) => c.submit(email: 'a@b.c', password: 'secret1'),
      expect: () => [
        _loading,
        const AuthFormState(
          status: AuthFormStatus.failure,
          errorMessage: AppStrings.errorInvalidCredentials,
        ),
      ],
    );

    blocTest<LoginCubit, AuthFormState>(
      'ignores a second tap while loading',
      seed: () => _loading,
      build: () => LoginCubit(login),
      act: (c) => c.submit(email: 'a@b.c', password: 'secret1'),
      expect: () => <AuthFormState>[],
      verify: (_) => verifyZeroInteractions(login),
    );
  });

  group('RegisterCubit', () {
    blocTest<RegisterCubit, AuthFormState>(
      'loading → success',
      setUp: () => when(() => register(_params)).thenAnswer((_) async => const Right(_user)),
      build: () => RegisterCubit(register),
      act: (c) => c.submit(email: 'a@b.c', password: 'secret1'),
      expect: () => [_loading, const AuthFormState(status: AuthFormStatus.success)],
    );

    blocTest<RegisterCubit, AuthFormState>(
      'email already in use',
      setUp: () => when(() => register(_params)).thenAnswer(
        (_) async => const Left(AuthFailure('raw', code: 'email-already-in-use')),
      ),
      build: () => RegisterCubit(register),
      act: (c) => c.submit(email: 'a@b.c', password: 'secret1'),
      expect: () => [
        _loading,
        const AuthFormState(
          status: AuthFormStatus.failure,
          errorMessage: AppStrings.errorEmailInUse,
        ),
      ],
    );

    test('does not emit after being closed (router left the page)', () async {
      when(() => register(_params)).thenAnswer((_) async {
        await Future<void>.delayed(Duration.zero);
        return const Right(_user);
      });
      final cubit = RegisterCubit(register);
      final pending = cubit.submit(email: 'a@b.c', password: 'secret1');
      await cubit.close();
      await expectLater(pending, completes);
    });
  });
}
