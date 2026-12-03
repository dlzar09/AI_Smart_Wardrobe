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
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/item_image.dart';
import '../../domain/entities/detected_attributes_entity.dart';
import '../cubit/add_item_cubit.dart';

/// 07 · Add — AI-Detected Details ("Review details").
class ReviewDetailsScreen extends StatelessWidget {
  const ReviewDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final heroHeight = math.min(290.0, MediaQuery.sizeOf(context).height * 0.34);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<AddItemCubit, AddItemState>(
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            (current.message != null && previous.message != current.message),
        listener: (context, state) {
          if (state.status == AddItemStatus.saved) {
            context.go(AppRoutes.item(state.savedId!));
          } else if (state.message != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message!)));
          }
        },
        builder: (context, state) {
          final cubit = context.read<AddItemCubit>();
          final draft = state.draft;
          final detected = state.detected;
          if (draft == null || detected == null) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => context.go(AppRoutes.wardrobe),
            );
            return const Scaffold();
          }
          void editDetails() => context.push(AppRoutes.addDetails);

          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const AppTopBar(title: 'Review details'),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s20,
                        AppSpacing.s8,
                        AppSpacing.s20,
                        AppSpacing.s24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: heroHeight,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ItemImage(
                                  draft.imagePath,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.xl),
                                ),
                                if (detected.backgroundRemoved)
                                  const Positioned(
                                    top: 14,
                                    left: 14,
                                    child: _SuccessPill('Background removed'),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          Row(
                            children: [
                              const AppIcon(
                                AppIcons.checkCircle,
                                size: 18,
                                color: AppColors.statusSuccess,
                              ),
                              const SizedBox(width: AppSpacing.s8),
                              Expanded(
                                child: Text(
                                  '${detected.attributeCount} attributes '
                                  'detected — tap any to edit',
                                  style: AppTextStyles.bodySmall
                                      .copyWith(color: AppColors.textSecondary),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          AppTextField(
                            label: 'Name',
                            leadingIcon: AppIcons.tag,
                            initialValue: draft.name,
                            textCapitalization: TextCapitalization.words,
                            onChanged: cubit.nameChanged,
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          _AttributesCard(
                            detected: detected,
                            onEdit: editDetails,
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
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Edit details',
                        variant: AppButtonVariant.secondary,
                        onPressed: editDetails,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: AppButton(
                        label: 'Save to wardrobe',
                        isLoading: state.status == AddItemStatus.saving,
                        onPressed: draft.name.trim().isEmpty ? null : cubit.save,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AttributesCard extends StatelessWidget {
  const _AttributesCard({required this.detected, required this.onEdit});

  final DetectedAttributesEntity detected;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String, int?)>[
      (
        'Category',
        [
          detected.category.value.label,
          ?detected.subcategory?.value,
        ].join(' · '),
        detected.category.percent,
      ),
      if (detected.colorName != null)
        ('Color', detected.colorName!.value, detected.colorName!.percent),
      if (detected.fabric != null)
        ('Fabric', detected.fabric!.value, detected.fabric!.percent),
      if (detected.pattern != null)
        ('Pattern', detected.pattern!.value, detected.pattern!.percent),
      if (detected.seasons.isNotEmpty)
        ('Season', detected.seasons.map((s) => s.label).join(' · '), null),
      if (detected.occasions.isNotEmpty)
        ('Occasions', detected.occasions.join(' · '), null),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.borderSubtle),
              InkWell(
                onTap: onEdit,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Text(
                        rows[i].$1,
                        style: AppTextStyles.bodyLarge
                            .copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: Text(
                          rows[i].$2,
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelLarge.copyWith(fontSize: 17),
                        ),
                      ),
                      if (rows[i].$3 != null) ...[
                        const SizedBox(width: AppSpacing.s8),
                        _ConfidenceBadge(percent: rows[i].$3!),
                      ],
                      const SizedBox(width: AppSpacing.s12),
                      const AppIcon(
                        AppIcons.pencil,
                        size: 18,
                        color: AppColors.iconSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Confidence: green when the AI is sure (≥ 80%), clay when it's a guess.
class _ConfidenceBadge extends StatelessWidget {
  const _ConfidenceBadge({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final sure = percent >= 80;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8, vertical: 2),
      decoration: BoxDecoration(
        color: sure ? AppColors.statusSuccessSubtle : AppColors.accentSubtle,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        '$percent%',
        style: AppTextStyles.labelSmall.copyWith(
          color: sure ? AppColors.statusSuccess : AppColors.textAccent,
        ),
      ),
    );
  }
}

class _SuccessPill extends StatelessWidget {
  const _SuccessPill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.statusSuccessSubtle,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppIcon(AppIcons.check, size: 14, color: AppColors.statusSuccess),
          const SizedBox(width: AppSpacing.s4),
          Text(
            text,
            style: AppTextStyles.labelMedium
                .copyWith(color: AppColors.statusSuccess),
          ),
        ],
      ),
    );
  }
}
