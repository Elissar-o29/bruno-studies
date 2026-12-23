import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../../../shared/widgets/bruno_image.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/verify_email_cubit.dart';
import '../cubit/verify_email_state.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/verify_success_card.dart';

/// idle → checking (button spinner) → verified (success card + continue).
/// The back arrow logs out (the router then shows Startup).
class VerifyEmailPage extends StatelessWidget {
  const VerifyEmailPage({super.key});

  Future<void> _continue(BuildContext context) async {
    await context.read<AuthCubit>().refresh();
    if (context.mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final email = context.select((AuthCubit c) => c.state.user?.email) ?? '';

    return BlocConsumer<VerifyEmailCubit, VerifyEmailState>(
      listenWhen: (_, s) => s.message != null,
      listener: (context, s) =>
          context.showAppSnackBar(s.message!, isError: s.isError),
      builder: (context, state) {
        final verified = state.status == VerifyEmailStatus.verified;
        final cubit = context.read<VerifyEmailCubit>();

        return AuthScaffold(
          title: AppStrings.verifyTitle,
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [const Text(AppStrings.verifySentTo), Text(email)],
          ),
          bottom: BrunoImage(
            size: AppSizes.brunoAuth,
            mood: verified ? BrunoMood.happy : BrunoMood.thinking,
          ),
          onBack: () => context.read<AuthCubit>().logout(),
          children: verified
              ? [
                  const Center(child: VerifySuccessCard()),
                  AppSpacing.gapLg,
                  Center(
                    child: _ContinueButton(onTap: () => _continue(context)),
                  ),
                ]
              : [
                  AppSpacing.gapXl,
                  Center(
                    child: PrimaryButton(
                      label: AppStrings.verifyButton,
                      isLoading: state.status == VerifyEmailStatus.checking,
                      onPressed: cubit.verify,
                    ),
                  ),
                  AppSpacing.gapLg,
                  AuthFooterLink(
                    question: AppStrings.didntGetIt,
                    link: state.canResend
                        ? AppStrings.resendEmail
                        : AppStrings.resendIn(state.resendCooldown),
                    onTap: state.canResend ? cubit.resend : null,
                  ),
                ],
        );
      },
    );
  }
}

class _ContinueButton extends StatelessWidget {
  const _ContinueButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return TextButton.icon(
      onPressed: onTap,
      iconAlignment: IconAlignment.end,
      icon: Icon(Icons.arrow_forward, color: color, size: AppSizes.iconMd),
      label: Text(
        AppStrings.continueToApp,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}
