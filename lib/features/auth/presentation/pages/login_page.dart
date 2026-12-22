import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../cubit/auth_form_state.dart';
import '../cubit/login_cubit.dart';
import '../utils/auth_form_fields.dart';
import '../utils/auth_navigation.dart';
import '../utils/bruno_form_reactions.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_scaffold.dart';

/// On success the router moves on (verify email or home) by itself.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with BrunoFormReactions {
  final _email = TextEditingController();
  final _password = TextEditingController();
  AuthFormFields _form = const AuthFormFields.login();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _update(AuthFormFields form) {
    if (mounted) setState(() => _form = form);
  }

  void _submit() {
    if (!_form.canSubmit) return _update(_form.touchAll());
    FocusScope.of(context).unfocus();
    context.read<LoginCubit>().submit(
      email: _email.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginCubit, AuthFormState>(
      listenWhen: (_, s) => s.status == AuthFormStatus.failure,
      listener: (context, s) {
        brunoFail();
        context.showAppSnackBar(s.errorMessage!, isError: true);
      },
      builder: (context, state) => withBrunoMood(
        (mood) => AuthScaffold(
          title: AppStrings.loginTitle,
          subtitle: const Text(AppStrings.loginSubtitle),
          brunoMood: mood,
          brunoReaction: brunoReaction,
          onBack: () => goBackToStartup(context),
          children: [
            AutofillGroup(
              child: Column(
                children: [
                  AppTextField(
                    label: AppStrings.emailLabel,
                    controller: _email,
                    enabled: !state.isLoading,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    errorText: _form.errorFor(AuthField.email),
                    onChanged: (v) =>
                        _update(_form.changed(AuthField.email, v)),
                    onLeave: () => _update(_form.left(AuthField.email)),
                  ),
                  AppSpacing.gapSm,
                  AppTextField(
                    label: AppStrings.passwordLabel,
                    controller: _password,
                    enabled: !state.isLoading,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    errorText: _form.errorFor(AuthField.password),
                    onChanged: (v) =>
                        _update(_form.changed(AuthField.password, v)),
                    onLeave: () => _update(_form.left(AuthField.password)),
                    onPasswordStateChanged: reportPassword(_password),
                    onSubmitted: (_) => _submit(),
                  ),
                ],
              ),
            ),
            AppSpacing.gapLg,
            Center(
              child: PrimaryButton(
                label: AppStrings.loginButton,
                isLoading: state.isLoading,
                onPressed: _form.canSubmit ? _submit : null,
              ),
            ),
            AppSpacing.gapSm,
            AuthFooterLink(
              question: AppStrings.noAccountQuestion,
              link: AppStrings.signupLink,
              onTap: state.isLoading
                  ? null
                  : () => context.pushReplacement(AppRoutes.register),
            ),
          ],
        ),
      ),
    );
  }
}
