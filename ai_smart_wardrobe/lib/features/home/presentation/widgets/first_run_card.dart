import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/dashed_border.dart';
import '../../../../core/widgets/item_image.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';

/// 04 · Home — First Run: progress towards the five pieces that unlock the
/// first AI outfit.
class FirstRunCard extends StatelessWidget {
  const FirstRunCard({
    super.key,
    required this.items,
    required this.target,
    required this.onAddClothes,
    this.footnote,
  });

  final List<ClothingItemEntity> items;
  final int target;
  final VoidCallback onAddClothes;

  /// Replaces the default hint (used when pieces exist but don't combine).
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final added = items.length.clamp(0, target);
    final missing = target - added;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s20),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppShadows.medium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 70,
            child: Row(
              children: [
                for (var i = 0; i < target; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: i < added
                        ? ItemImage(
                            items[i].imagePath,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          )
                        : GestureDetector(
                            onTap: onAddClothes,
                            child: const DashedBorder(
                              radius: AppRadius.md,
                              child: Center(
                                child: AppIcon(
                                  AppIcons.plus,
                                  size: 18,
                                  color: AppColors.iconSecondary,
                                ),
                              ),
                            ),
                          ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s20),
          Text(
            '$added OF $target PIECES ADDED',
            style: AppTextStyles.overline.copyWith(color: AppColors.textAccent),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            missing == 0
                ? 'Almost there — your pieces need one more match'
                : 'Add $missing more ${missing == 1 ? 'piece' : 'pieces'} to '
                    'unlock your first AI outfit',
            style: AppTextStyles.titleLarge,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            footnote ??
                'Start with what you wear most — a top, a bottom and a pair of '
                    'shoes is perfect.',
            style:
                AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s20),
          Row(
            children: [
              for (var i = 0; i < target; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.s4),
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color:
                          i < added ? AppColors.accentDefault : AppColors.bgMuted,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          AppButton(
            label: 'Add clothes',
            leadingIcon: AppIcons.camera,
            onPressed: onAddClothes,
          ),
        ],
      ),
    );
  }
}
