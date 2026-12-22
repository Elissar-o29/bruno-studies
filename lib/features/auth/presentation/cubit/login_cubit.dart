import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/credentials_params.dart';
import '../../domain/usecases/login.dart';
import '../utils/auth_error_messages.dart';
import 'auth_form_state.dart';

/// On success the router redirects (to verify email or home) by itself.
class LoginCubit extends Cubit<AuthFormState> {
  LoginCubit(this._login) : super(const AuthFormState());

  final Login _login;

  Future<void> submit({required String email, required String password}) async {
    if (state.isLoading) return;
    emit(const AuthFormState(status: AuthFormStatus.loading));
    final result = await _login(
      CredentialsParams(email: email, password: password),
    );
    if (isClosed) return;
    emit(
      result.match(
        (failure) => AuthFormState(
          status: AuthFormStatus.failure,
          errorMessage: authErrorMessage(failure),
        ),
        (_) => const AuthFormState(status: AuthFormStatus.success),
      ),
    );
  }
}
