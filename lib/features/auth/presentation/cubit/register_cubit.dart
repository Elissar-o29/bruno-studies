import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/credentials_params.dart';
import '../../domain/usecases/register.dart';
import '../utils/auth_error_messages.dart';
import 'auth_form_state.dart';

/// On success the router redirects to verify email by itself.
/// Signing up signs the user in, so the router may leave this page before
/// the call finishes — hence the `isClosed` check.
class RegisterCubit extends Cubit<AuthFormState> {
  RegisterCubit(this._register) : super(const AuthFormState());

  final Register _register;

  Future<void> submit({required String email, required String password}) async {
    if (state.isLoading) return;
    emit(const AuthFormState(status: AuthFormStatus.loading));
    final result = await _register(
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
