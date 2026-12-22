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
import '../cubit/register_cubit.dart';
import '../utils/auth_form_fields.dart';
import '../utils/auth_navigation.dart';
import '../utils/bruno_form_reactions.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_scaffold.dart';

/// "Create account". On success the router moves to Verify email by itself.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> with BrunoFormReactions {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  AuthFormFields _form = const AuthFormFields.register();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _update(AuthFormFields form) {
    if (mounted) setState(() => _form = form);
  }

  void _submit() {
    if (!_form.canSubmit) return _update(_form.touchAll());
    FocusScope.of(context).unfocus();
    context.read<RegisterCubit>().submit(
      email: _email.text,
      password: _password.text,
    );
  }

  /// Wires one field to the live validation state.
  ({String? errorText, ValueChanged<String> onChanged, VoidCallback onLeave})
  _live(AuthField field) => (
    errorText: _form.errorFor(field),
    onChanged: (v) => _update(_form.changed(field, v)),
    onLeave: () => _update(_form.left(field)),
  );

  @override
  Widget build(BuildContext context) {
    final email = _live(AuthField.email);
    final password = _live(AuthField.password);
    final confirm = _live(AuthField.confirmPassword);

    return BlocConsumer<RegisterCubit, AuthFormState>(
      listenWhen: (_, s) => s.status == AuthFormStatus.failure,
      listener: (context, s) {
        brunoFail();
        context.showAppSnackBar(s.errorMessage!, isError: true);
      },
      builder: (context, state) => withBrunoMood(
        (mood) => AuthScaffold(
          title: AppStrings.registerTitle,
          subtitle: const Text(AppStrings.registerSubtitle),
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
                    errorText: email.errorText,
                    onChanged: email.onChanged,
                    onLeave: email.onLeave,
                  ),
                  AppSpacing.gapSm,
                  AppTextField(
                    label: AppStrings.passwordLabel,
                    controller: _password,
                    enabled: !state.isLoading,
                    isPassword: true,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    errorText: password.errorText,
                    onChanged: password.onChanged,
                    onLeave: password.onLeave,
                    onPasswordStateChanged: reportPassword(_password),
                  ),
                  AppSpacing.gapSm,
                  AppTextField(
                    label: AppStrings.confirmPasswordLabel,
                    controller: _confirm,
                    enabled: !state.isLoading,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    errorText: confirm.errorText,
                    onChanged: confirm.onChanged,
                    onLeave: confirm.onLeave,
                    onPasswordStateChanged: reportPassword(_confirm),
                    onSubmitted: (_) => _submit(),
                  ),
                ],
              ),
            ),
            AppSpacing.gapLg,
            Center(
              child: PrimaryButton(
                label: AppStrings.registerButton,
                isLoading: state.isLoading,
                onPressed: _form.canSubmit ? _submit : null,
              ),
            ),
            AppSpacing.gapSm,
            AuthFooterLink(
              question: AppStrings.haveAccountQuestion,
              link: AppStrings.loginLink,
              onTap: state.isLoading
                  ? null
                  : () => context.pushReplacement(AppRoutes.login),
            ),
          ],
        ),
      ),
    );
  }
}
