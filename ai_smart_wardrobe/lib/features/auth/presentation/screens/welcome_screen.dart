import 'dart:math' as math;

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
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/text_link_row.dart';
import '../cubit/sign_in_cubit.dart';
import '../widgets/auth_error_snackbar.dart';
import '../widgets/social_auth_buttons.dart';

/// 05 · Welcome
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final heroHeight = math.min(330.0, MediaQuery.sizeOf(context).height * 0.39);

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
            body: SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.s24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: heroHeight,
                    width: double.infinity,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(AppRadius.hero),
                      ),
                      child: ColoredBox(
                        color: AppColors.bgImage,
                        child: Image.asset(
                          AppAssets.onboardingContext,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s24,
                      22,
                      AppSpacing.s24,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const AppLogo(size: 32, radius: 10),
                            const SizedBox(width: AppSpacing.s16),
                            Text('Wardrop', style: AppTextStyles.wordmarkSmall),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Your personal AI stylist',
                          style: AppTextStyles.displayMedium,
                        ),
                        const SizedBox(height: AppSpacing.s10),
                        Text(
                          'Outfits from the clothes you already own — styled '
                          'for the weather, your plans and you.',
                          style: AppTextStyles.bodyLarge
                              .copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 22),
                        AppButton(
                          label: 'Create account',
                          onPressed: state.isSubmitting
                              ? null
                              : () => context.push(AppRoutes.signUp),
                        ),
                        const SizedBox(height: AppSpacing.s10),
                        SocialAuthButtons(
                          layout: SocialButtonsLayout.stacked,
                          loadingProvider: state.activeProvider,
                          enabled: !state.isSubmitting,
                          onPressed: context.read<SignInCubit>().signInWith,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.s8,
                    ),
                    child: Center(
                      child: TextLinkRow(
                        text: 'Already have an account?',
                        linkText: 'Sign in',
                        onTap: () => context.push(AppRoutes.signIn),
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
