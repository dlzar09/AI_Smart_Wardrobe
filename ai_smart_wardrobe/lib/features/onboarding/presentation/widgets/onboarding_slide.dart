import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/screen_intro.dart';
import '../../domain/entities/onboarding_page_entity.dart';

/// One onboarding story: 460px hero photo with rounded bottom corners,
/// optional Skip pill, then overline / title / body.
class OnboardingSlide extends StatelessWidget {
  const OnboardingSlide({super.key, required this.page, required this.onSkip});

  final OnboardingPageEntity page;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final heroHeight = math.min(460.0, screenHeight * 0.54);
    final topInset = MediaQuery.paddingOf(context).top;

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      // Leaves room for the fixed pager at the bottom.
      padding: const EdgeInsets.only(bottom: 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: heroHeight,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(AppRadius.hero),
                  ),
                  child: ColoredBox(
                    color: AppColors.bgImage,
                    child: Image.asset(page.imagePath, fit: BoxFit.cover),
                  ),
                ),
                if (page.showSkip)
                  Positioned(
                    top: topInset + AppSpacing.s6,
                    right: AppSpacing.s24,
                    child: _SkipPill(onTap: onSkip),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s24,
              AppSpacing.s28,
              AppSpacing.s24,
              0,
            ),
            child: ScreenIntro(
              overline: page.overline,
              title: page.title,
              body: page.description,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkipPill extends StatelessWidget {
  const _SkipPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bgSurface,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: AppSpacing.s8,
          ),
          child: Text('Skip', style: AppTextStyles.labelMedium),
        ),
      ),
    );
  }
}
