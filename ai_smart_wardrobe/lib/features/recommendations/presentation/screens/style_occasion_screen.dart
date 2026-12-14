import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/screen_intro.dart';
import '../../../outfits/presentation/widgets/occasion_grid.dart';
import '../cubit/recommendation_cubit.dart';

/// 05 · 01 Style an Occasion — Choose
class StyleOccasionScreen extends StatelessWidget {
  const StyleOccasionScreen({super.key});

  Future<void> _pickDate(BuildContext context) async {
    final cubit = context.read<RecommendationCubit>();
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: cubit.state.date ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date != null) cubit.selectWhen(StyleWhen.date, date: date);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocBuilder<RecommendationCubit, RecommendationState>(
        builder: (context, state) {
          final cubit = context.read<RecommendationCubit>();
          final w = state.weather;
          final intro = w == null
              ? 'Pick what it’s for and when — I’ll check the forecast.'
              : '${state.when == StyleWhen.tonight ? 'Tonight' : 'Today'} is '
                  '${w.condition.label.toLowerCase()} and ${w.temperature}°, '
                  'dropping to ${w.evening}° after 10 PM.';
          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const AppTopBar(title: 'Style an occasion'),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s20,
                        AppSpacing.s8,
                        AppSpacing.s20,
                        AppSpacing.s24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ScreenIntro(title: 'What’s the occasion?', body: intro),
                          const SizedBox(height: AppSpacing.s20),
                          OccasionGrid(
                            selected: state.occasion,
                            onSelected: cubit.selectOccasion,
                          ),
                          const SizedBox(height: AppSpacing.s24),
                          Text('When', style: AppTextStyles.titleSmall),
                          const SizedBox(height: AppSpacing.s12),
                          Wrap(
                            spacing: AppSpacing.s8,
                            runSpacing: AppSpacing.s8,
                            children: [
                              for (final when in StyleWhen.values.take(3))
                                AppChip(
                                  label: when.label,
                                  size: AppChipSize.medium,
                                  selected: state.when == when,
                                  onTap: () => cubit.selectWhen(when),
                                ),
                              _DateChip(
                                label: state.when == StyleWhen.date &&
                                        state.date != null
                                    ? DateFormat('EEE d MMM').format(state.date!)
                                    : 'Pick a date',
                                selected: state.when == StyleWhen.date,
                                onTap: () => _pickDate(context),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: BottomActionBar(
              children: [
                AppButton(
                  label: 'Style me',
                  variant: AppButtonVariant.accent,
                  leadingIcon: AppIcons.sparkles,
                  onPressed: () {
                    cubit.styleMe();
                    context.push(AppRoutes.styleGenerating);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.textOnPrimary : AppColors.textPrimary;
    return Material(
      color: selected ? AppColors.actionPrimary : AppColors.bgSurface,
      shape: StadiumBorder(
        side: selected
            ? BorderSide.none
            : const BorderSide(color: AppColors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(AppIcons.calendar, size: 15, color: color),
              const SizedBox(width: AppSpacing.s6),
              Text(label, style: AppTextStyles.labelMedium.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
