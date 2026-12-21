import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_planner/core/error/failures.dart';
import 'package:study_planner/core/usecase/usecase.dart';
import 'package:study_planner/features/auth/domain/entities/app_user.dart';
import 'package:study_planner/features/auth/domain/usecases/get_current_user.dart';
import 'package:study_planner/features/auth/domain/usecases/logout.dart';
import 'package:study_planner/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:study_planner/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:study_planner/features/auth/presentation/cubit/auth_state.dart';

class _MockWatch extends Mock implements WatchAuthState {}

class _MockGetCurrent extends Mock implements GetCurrentUser {}

class _MockLogout extends Mock implements Logout {}

const _unverified = AppUser(uid: 'u', email: 'a@b.c', displayName: 'a', emailVerified: false);
const _verified = AppUser(uid: 'u', email: 'a@b.c', displayName: 'a', emailVerified: true);

void main() {
  late _MockWatch watch;
  late _MockGetCurrent getCurrent;
  late _MockLogout logout;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    watch = _MockWatch();
    getCurrent = _MockGetCurrent();
    logout = _MockLogout();
  });

  AuthCubit build() =>
      AuthCubit(watchAuthState: watch, getCurrentUser: getCurrent, logout: logout);

  test('starts unknown', () => expect(build().state, const AuthState.unknown()));

  blocTest<AuthCubit, AuthState>(
    'maps auth events to statuses',
    setUp: () => when(() => watch(any())).thenAnswer(
      (_) => Stream.fromIterable(const [
        Right<Failure, AppUser?>(null),
        Right(_unverified),
        Right(_verified),
      ]),
    ),
    build: build,
    act: (c) => c.start(),
    expect: () => [
      const AuthState.unauthenticated(),
      AuthState.fromUser(_unverified),
      AuthState.fromUser(_verified),
    ],
    verify: (c) {
      expect(c.state.status, AuthStatus.authenticated);
    },
  );

  blocTest<AuthCubit, AuthState>(
    'a stream failure counts as signed out',
    setUp: () => when(() => watch(any())).thenAnswer(
      (_) => Stream.value(const Left(ServerFailure('x'))),
    ),
    build: build,
    act: (c) => c.start(),
    expect: () => [const AuthState.unauthenticated()],
  );

  blocTest<AuthCubit, AuthState>(
    'refresh re-reads the current user',
    setUp: () => when(() => getCurrent(any()))
        .thenAnswer((_) async => const Right(_verified)),
    build: build,
    act: (c) => c.refresh(),
    expect: () => [AuthState.fromUser(_verified)],
  );

  test('logout calls the use case', () async {
    when(() => logout(any())).thenAnswer((_) async => const Right(unit));
    await build().logout();
    verify(() => logout(const NoParams())).called(1);
  });
}
