import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/item_image.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/outfit_entity.dart';

/// Compact outfit card: three photos, title, subtitle, AI match badge and two
/// actions (Alternatives "Wear this / Compare", Stylist "View outfit / Swap").
class OutfitSummaryCard extends StatelessWidget {
  const OutfitSummaryCard({
    super.key,
    required this.outfit,
    required this.subtitle,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
  });

  final OutfitEntity outfit;
  final String subtitle;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    final photos = outfit.items.take(3).toList();
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppShadows.medium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 130,
            child: Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: i < photos.length
                        ? ItemImage(
                            photos[i].imagePath,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          )
                        : const SizedBox(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        outfit.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                StatusBadge(
                  label: '${outfit.score}%',
                  icon: AppIcons.sparkles,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: primaryLabel,
                  size: AppButtonSize.small,
                  onPressed: onPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: AppButton(
                  label: secondaryLabel,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.small,
                  onPressed: onSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
