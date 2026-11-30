import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../cubit/home_cubit.dart';

/// Temporary landing screen after onboarding. Replaced by
/// "03 — Home Dashboard" in the next step.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<HomeCubit, HomeState>(
        listenWhen: (previous, current) => current.signedOut,
        listener: (context, state) => context.go(AppRoutes.welcome),
        builder: (context, state) {
          final name = state.user?.firstName;
          return Scaffold(
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOU’RE ALL SET',
                      style: AppTextStyles.overline
                          .copyWith(color: AppColors.textAccent),
                    ),
                    const SizedBox(height: AppSpacing.s10),
                    Text(
                      name == null ? 'Welcome' : 'Welcome, $name',
                      style: AppTextStyles.displayMedium,
                    ),
                    const SizedBox(height: AppSpacing.s10),
                    Text(
                      'The Home Dashboard is the next section to build.',
                      style: AppTextStyles.bodyLarge
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    const Spacer(),
                    AppButton(
                      label: 'Sign out',
                      variant: AppButtonVariant.secondary,
                      onPressed: context.read<HomeCubit>().signOut,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
