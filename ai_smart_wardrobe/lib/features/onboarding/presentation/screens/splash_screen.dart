import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_logo.dart';
import '../cubit/splash_cubit.dart';

/// 01 · Splash
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const _routes = {
    SplashDestination.onboarding: AppRoutes.onboarding,
    SplashDestination.welcome: AppRoutes.welcome,
    SplashDestination.setup: AppRoutes.setupStyle,
    SplashDestination.home: AppRoutes.home,
  };

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listenWhen: (previous, current) => current.destination != null,
      listener: (context, state) => context.go(_routes[state.destination]!),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.darkScreenOverlay,
        child: Scaffold(
          backgroundColor: AppColors.bgInverse,
          body: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppLogo(size: 88, radius: 26),
                      const SizedBox(height: AppSpacing.s20),
                      Text(
                        'Wardrop',
                        style: AppTextStyles.wordmarkLarge
                            .copyWith(color: AppColors.textInverse),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        'Your wardrobe, quietly styled.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyLarge
                            .copyWith(color: AppColors.textInverse),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: AppSpacing.s12,
                  child: Text(
                    'Styled by AI · Worn by you',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.textInverse),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
