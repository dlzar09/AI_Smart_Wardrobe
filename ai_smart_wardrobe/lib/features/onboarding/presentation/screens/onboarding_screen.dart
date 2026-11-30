import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../cubit/onboarding_cubit.dart';
import '../widgets/onboarding_slide.dart';
import '../widgets/page_dots.dart';

/// 02–04 · Onboarding stories (Digitise, Outfits, Context).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next(OnboardingState state) {
    if (state.isLastPage) {
      context.read<OnboardingCubit>().finish();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<OnboardingCubit, OnboardingState>(
        listenWhen: (previous, current) =>
            current.status == OnboardingStatus.completed,
        listener: (context, state) => context.go(AppRoutes.welcome),
        builder: (context, state) {
          if (state.pages.isEmpty) return const Scaffold();

          return Scaffold(
            body: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: state.pages.length,
                  onPageChanged: context.read<OnboardingCubit>().pageChanged,
                  itemBuilder: (context, index) => OnboardingSlide(
                    page: state.pages[index],
                    onSkip: context.read<OnboardingCubit>().finish,
                  ),
                ),
                Positioned(
                  left: AppSpacing.s24,
                  right: AppSpacing.s24,
                  bottom: 0,
                  child: SafeArea(
                    top: false,
                    minimum: const EdgeInsets.only(bottom: AppSpacing.s16),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.s16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          PageDots(
                            count: state.pages.length,
                            activeIndex: state.currentIndex,
                          ),
                          AppButton(
                            label: state.isLastPage ? 'Get started' : 'Next',
                            size: AppButtonSize.medium,
                            fullWidth: false,
                            trailingIcon: AppIcons.arrowRight,
                            onPressed: () => _next(state),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
