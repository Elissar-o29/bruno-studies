import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/logout.dart';
import '../../domain/usecases/watch_auth_state.dart';
import 'auth_state.dart';

/// App-wide session state. The router listens to it to redirect between
/// startup / verify email / home.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required this._watchAuthState,
    required this._getCurrentUser,
    required this._logout,
  }) : super(const AuthState.unknown());

  final WatchAuthState _watchAuthState;
  final GetCurrentUser _getCurrentUser;
  final Logout _logout;
  StreamSubscription<Either<Failure, AppUser?>>? _subscription;

  void start() {
    _subscription ??= _watchAuthState(const NoParams()).listen(_onUser);
  }

  /// Re-reads the current user (e.g. right after the email got verified).
  Future<void> refresh() async =>
      _onUser(await _getCurrentUser(const NoParams()));

  Future<void> logout() => _logout(const NoParams());

  void _onUser(Either<Failure, AppUser?> result) {
    if (isClosed) return;
    emit(
      result.match(
        (_) => const AuthState.unauthenticated(),
        AuthState.fromUser,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
