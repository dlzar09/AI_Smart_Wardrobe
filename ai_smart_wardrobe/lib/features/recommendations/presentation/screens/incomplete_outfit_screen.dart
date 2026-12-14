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
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/settings_list.dart';
import '../../../wardrobe/presentation/widgets/add_item_sheet.dart';
import '../cubit/recommendation_cubit.dart';

/// 05 · 07 Recommendation — Can't Complete (Error)
class IncompleteOutfitScreen extends StatelessWidget {
  const IncompleteOutfitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<RecommendationCubit, RecommendationState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.status == RecommendationStatus.ready,
        listener: (context, state) =>
            context.pushReplacement(AppRoutes.styleResult),
        builder: (context, state) {
          final cubit = context.read<RecommendationCubit>();
          final failure = state.incomplete;
          final closest = failure?.closest;
          final relaxed = state.request?.relaxDressCode ?? false;
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  AppTopBar(title: state.occasion.label),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s20,
                        AppSpacing.s24,
                        AppSpacing.s20,
                        AppSpacing.s24,
                      ),
                      children: [
                        Center(
                          child: Container(
                            width: 80,
                            height: 80,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.statusError.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: const AppIcon(
                              AppIcons.alert,
                              size: 30,
                              color: AppColors.statusError,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s20),
                        Text(
                          'We couldn’t complete this look',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.s8),
                        Text(
                          failure?.message ?? state.message ?? '',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: AppSpacing.s24),
                        Text('What would help', style: AppTextStyles.titleMedium),
                        const SizedBox(height: AppSpacing.s12),
                        SettingsList(
                          rows: [
                            if (closest != null)
                              SettingsRow(
                                icon: AppIcons.sparkles,
                                title: 'Show the closest outfit (${closest.score}%)',
                                subtitle: closest.items
                                    .take(2)
                                    .map((i) => i.name)
                                    .join(' + '),
                                onTap: cubit.showClosest,
                              ),
                            SettingsRow(
                              icon: AppIcons.sliders,
                              title: 'Allow near-matches',
                              subtitle: 'Relax the dress code by one level',
                              toggle: relaxed,
                              onToggle: cubit.relaxDressCode,
                            ),
                            if (failure != null)
                              SettingsRow(
                                icon: AppIcons.camera,
                                title: 'Add ${failure.missing} to your wardrobe',
                                subtitle: 'Unlocks ${failure.unlocks} more outfits',
                                onTap: () => showAddItemSheet(context),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s24),
                        if (closest != null)
                          AppButton(
                            label: 'Show closest outfit',
                            onPressed: cubit.showClosest,
                          ),
                        const SizedBox(height: AppSpacing.s8),
                        AppButton(
                          label: 'Try a different occasion',
                          variant: AppButtonVariant.ghost,
                          onPressed: () => context.pop(),
                        ),
                      ],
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
