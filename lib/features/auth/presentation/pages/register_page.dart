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
import '../utils/auth_navigation.dart';
import '../utils/auth_validators.dart';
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
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<RegisterCubit>().submit(
      email: _email.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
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
            Form(
              key: _formKey,
              child: AutofillGroup(
                child: Column(
                  children: [
                    AppTextField(
                      label: AppStrings.emailLabel,
                      controller: _email,
                      enabled: !state.isLoading,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: AuthValidators.email,
                    ),
                    AppSpacing.gapSm,
                    AppTextField(
                      label: AppStrings.passwordLabel,
                      controller: _password,
                      enabled: !state.isLoading,
                      isPassword: true,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: AuthValidators.newPassword,
                      onPasswordStateChanged: reportPassword(_password),
                    ),
                    AppSpacing.gapSm,
                    AppTextField(
                      label: AppStrings.confirmPasswordLabel,
                      controller: _confirm,
                      enabled: !state.isLoading,
                      isPassword: true,
                      textInputAction: TextInputAction.done,
                      validator: (v) =>
                          AuthValidators.confirmPassword(v, _password.text),
                      onPasswordStateChanged: reportPassword(_confirm),
                      onSubmitted: (_) => _submit(),
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.gapLg,
            Center(
              child: PrimaryButton(
                label: AppStrings.registerButton,
                isLoading: state.isLoading,
                onPressed: _submit,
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
