import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';

/// "My wardrobe" and "Ask your stylist" shortcuts.
class QuickAccessRow extends StatelessWidget {
  const QuickAccessRow({
    super.key,
    required this.itemCount,
    required this.newCount,
    required this.onWardrobe,
    required this.onStylist,
  });

  final int itemCount;
  final int newCount;
  final VoidCallback onWardrobe;
  final VoidCallback onStylist;

  @override
  Widget build(BuildContext context) {
    final items = '$itemCount ${itemCount == 1 ? 'item' : 'items'}';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _QuickCard(
            icon: AppIcons.shirt,
            iconBackground: AppColors.bgSubtle,
            iconColor: AppColors.iconPrimary,
            title: 'My wardrobe',
            subtitle: newCount > 0 ? '$items · $newCount new' : items,
            onTap: onWardrobe,
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: _QuickCard(
            icon: AppIcons.sparkles,
            iconBackground: AppColors.accentSubtle,
            iconColor: AppColors.accentDefault,
            title: 'Ask your stylist',
            subtitle: '“What should I wear tomorrow?”',
            onTap: onStylist,
          ),
        ),
      ],
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final AppIcons icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconBackground,
                  shape: BoxShape.circle,
                ),
                child: AppIcon(icon, color: iconColor),
              ),
              const SizedBox(height: AppSpacing.s10),
              Text(title, style: AppTextStyles.labelLarge),
              const SizedBox(height: AppSpacing.s10),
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
      ),
    );
  }
}
