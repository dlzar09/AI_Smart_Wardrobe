import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_checkbox.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/labeled_divider.dart';
import '../../../../core/widgets/screen_intro.dart';
import '../../../../core/widgets/text_link_row.dart';
import '../../domain/entities/user_entity.dart';
import '../cubit/sign_up_cubit.dart';
import '../widgets/auth_error_snackbar.dart';
import '../widgets/auth_top_bar.dart';
import '../widgets/social_auth_buttons.dart';

/// 07 · Sign Up
class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SignUpCubit>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<SignUpCubit, SignUpState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          if (state.status == AuthFormStatus.success) {
            context.go(AppRoutes.setupStyle);
          } else if (state.status == AuthFormStatus.failure) {
            showAuthError(context, state.errorMessage);
          }
        },
        builder: (context, state) {
          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const AuthTopBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: AppSpacing.s40),
                      child: AutofillGroup(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s24,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: AppSpacing.s8),
                              const ScreenIntro(
                                title: 'Create your account',
                                body: 'It takes less than a minute.',
                              ),
                              const SizedBox(height: AppSpacing.s20),
                              AppTextField(
                                label: 'Full name',
                                hint: 'Your name',
                                leadingIcon: AppIcons.user,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.name],
                                errorText: state.fullNameError,
                                onChanged: cubit.fullNameChanged,
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                label: 'Email',
                                hint: 'you@example.com',
                                leadingIcon: AppIcons.mail,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                errorText: state.emailError,
                                onChanged: cubit.emailChanged,
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                label: 'Password',
                                hint: 'Create a password',
                                leadingIcon: AppIcons.lock,
                                isPassword: true,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [
                                  AutofillHints.newPassword,
                                ],
                                helperText:
                                    '8+ characters with at least one number',
                                errorText: state.passwordError,
                                onChanged: cubit.passwordChanged,
                                onSubmitted: (_) => cubit.submit(),
                              ),
                              const SizedBox(height: 14),
                              _TermsRow(
                                accepted: state.acceptedTerms,
                                showError: state.termsError,
                                onChanged: cubit.termsChanged,
                              ),
                              const SizedBox(height: 22),
                              AppButton(
                                label: 'Create account',
                                isLoading:
                                    state.activeProvider == AuthProvider.email,
                                onPressed:
                                    state.isSubmitting ? null : cubit.submit,
                              ),
                              const SizedBox(height: 18),
                              const LabeledDivider(label: 'or continue with'),
                              const SizedBox(height: 18),
                              SocialAuthButtons(
                                loadingProvider:
                                    state.activeProvider == AuthProvider.email
                                        ? null
                                        : state.activeProvider,
                                enabled: !state.isSubmitting,
                                onPressed: cubit.signUpWith,
                              ),
                              const SizedBox(height: AppSpacing.s12),
                              TextLinkRow(
                                text: 'Already have an account?',
                                linkText: 'Sign in',
                                onTap: () =>
                                    context.pushReplacement(AppRoutes.signIn),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TermsRow extends StatelessWidget {
  const _TermsRow({
    required this.accepted,
    required this.showError,
    required this.onChanged,
  });

  final bool accepted;
  final bool showError;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(!accepted),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCheckbox(value: accepted, onChanged: onChanged),
              const SizedBox(width: AppSpacing.s10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    'I agree to the Terms of Service and Privacy Policy',
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showError) ...[
          const SizedBox(height: AppSpacing.s8),
          Text(
            'Please accept the terms to continue',
            style: AppTextStyles.caption.copyWith(color: AppColors.statusError),
          ),
        ],
      ],
    );
  }
}
