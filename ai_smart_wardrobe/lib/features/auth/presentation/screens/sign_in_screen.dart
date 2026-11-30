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
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/labeled_divider.dart';
import '../../../../core/widgets/screen_intro.dart';
import '../../../../core/widgets/text_link_row.dart';
import '../../domain/entities/user_entity.dart';
import '../cubit/sign_in_cubit.dart';
import '../widgets/auth_error_snackbar.dart';
import '../widgets/auth_top_bar.dart';
import '../widgets/social_auth_buttons.dart';

/// 06 · Sign In
class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SignInCubit>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<SignInCubit, SignInState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          if (state.status == AuthFormStatus.success) {
            context.go(
              state.destination == AuthDestination.home
                  ? AppRoutes.home
                  : AppRoutes.setupStyle,
            );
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
                                title: 'Welcome back',
                                body: 'Sign in to see today’s outfit.',
                              ),
                              const SizedBox(height: AppSpacing.s24),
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
                              const SizedBox(height: AppSpacing.s16),
                              AppTextField(
                                label: 'Password',
                                hint: 'Your password',
                                leadingIcon: AppIcons.lock,
                                isPassword: true,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                errorText: state.passwordError,
                                onChanged: cubit.passwordChanged,
                                onSubmitted: (_) => cubit.submit(),
                              ),
                              const SizedBox(height: AppSpacing.s16),
                              Align(
                                alignment: Alignment.centerRight,
                                child: GestureDetector(
                                  onTap: () => ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Password reset isn’t available yet.',
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    'Forgot password?',
                                    style: AppTextStyles.labelMedium
                                        .copyWith(color: AppColors.textAccent),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s24),
                              AppButton(
                                label: 'Sign in',
                                isLoading:
                                    state.activeProvider == AuthProvider.email,
                                onPressed:
                                    state.isSubmitting ? null : cubit.submit,
                              ),
                              const SizedBox(height: AppSpacing.s20),
                              const LabeledDivider(label: 'or continue with'),
                              const SizedBox(height: AppSpacing.s20),
                              SocialAuthButtons(
                                loadingProvider:
                                    state.activeProvider == AuthProvider.email
                                        ? null
                                        : state.activeProvider,
                                enabled: !state.isSubmitting,
                                onPressed: cubit.signInWith,
                              ),
                              const SizedBox(height: AppSpacing.s16),
                              TextLinkRow(
                                text: 'New to Wardrop?',
                                linkText: 'Create account',
                                onTap: () =>
                                    context.pushReplacement(AppRoutes.signUp),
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
