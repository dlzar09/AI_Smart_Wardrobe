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
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../cubit/recommendation_cubit.dart';

/// 05 · 02 Style an Occasion — Generating
class GeneratingScreen extends StatelessWidget {
  const GeneratingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<RecommendationCubit, RecommendationState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          switch (state.status) {
            case RecommendationStatus.ready:
              context.pushReplacement(AppRoutes.styleResult);
            case RecommendationStatus.incomplete:
              context.pushReplacement(AppRoutes.styleIncomplete);
            case RecommendationStatus.failure:
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message ?? 'Something went wrong.')),
              );
              context.pop();
            case RecommendationStatus.choosing:
            case RecommendationStatus.generating:
              break;
          }
        },
        builder: (context, state) {
          final w = state.request?.weather ?? state.weather;
          final steps = state.steps(w?.temperature ?? 0, w?.evening ?? 0);
          final pieces = state.request?.wardrobe.length;
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  AppTopBar(title: state.occasion.label),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s20,
                        AppSpacing.s12,
                        AppSpacing.s20,
                        AppSpacing.s24,
                      ),
                      child: Column(
                        children: [
                          const _AiRing(),
                          const SizedBox(height: AppSpacing.s20),
                          Text(
                            'Styling your ${state.occasion.lower}…',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.displayMedium.copyWith(fontSize: 28),
                          ),
                          const SizedBox(height: AppSpacing.s10),
                          Text(
                            pieces == null
                                ? 'Looking through your wardrobe…'
                                : 'Looking through $pieces pieces for something '
                                    '${state.occasion.formality >= 3.4 ? 'elevated but relaxed' : 'easy and comfortable'}.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyLarge
                                .copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: AppSpacing.s20),
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.s16),
                            decoration: BoxDecoration(
                              color: AppColors.bgSurface,
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              border: Border.all(color: AppColors.borderSubtle),
                            ),
                            child: Column(
                              children: [
                                for (var i = 0; i < steps.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 14),
                                  _StepRow(
                                    label: steps[i],
                                    done: i < state.completedSteps,
                                    active: i == state.completedSteps,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s20),
                          for (var r = 0; r < 2; r++) ...[
                            if (r > 0) const SizedBox(height: AppSpacing.s10),
                            SizedBox(
                              height: 110,
                              child: Row(
                                children: [
                                  for (var c = 0; c < 3; c++) ...[
                                    if (c > 0) const SizedBox(width: AppSpacing.s10),
                                    Expanded(
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: (r + c).isEven
                                              ? AppColors.bgMuted
                                              : AppColors.bgSubtle,
                                          borderRadius:
                                              BorderRadius.circular(AppRadius.lg),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ],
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

class _AiRing extends StatelessWidget {
  const _AiRing();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 96,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const SizedBox.expand(
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppColors.accentDefault,
              backgroundColor: AppColors.accentSubtle,
            ),
          ),
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.accentSubtle,
              shape: BoxShape.circle,
            ),
            child: const AppIcon(
              AppIcons.sparkles,
              size: 34,
              color: AppColors.accentDefault,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.label, required this.done, required this.active});

  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox.square(
          dimension: 24,
          child: done
              ? Container(
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.statusSuccess,
                    shape: BoxShape.circle,
                  ),
                  child: const AppIcon(
                    AppIcons.check,
                    size: 14,
                    color: AppColors.iconInverse,
                  ),
                )
              : active
                  ? const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.accentDefault,
                      backgroundColor: AppColors.accentSubtle,
                    )
                  : Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: AppColors.borderDefault, width: 1.5),
                      ),
                    ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(
              color: done || active ? AppColors.textPrimary : AppColors.textTertiary,
            ),
          ),
        ),
      ],
    );
  }
}
