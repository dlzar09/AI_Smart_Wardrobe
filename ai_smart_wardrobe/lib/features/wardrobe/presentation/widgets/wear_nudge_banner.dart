import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';

/// Clay banner nudging the user towards pieces they haven't worn lately.
class WearNudgeBanner extends StatelessWidget {
  const WearNudgeBanner({super.key, required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pieces = count == 1 ? '1 piece hasn’t' : '$count pieces haven’t';
    return Material(
      color: AppColors.accentSubtle,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: AppSpacing.s12,
          ),
          child: Row(
            children: [
              const AppIcon(AppIcons.sparkles, color: AppColors.accentDefault),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Text(
                  '$pieces been worn in 60 days. Want to see them?',
                  style: AppTextStyles.bodyMedium,
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              const AppIcon(
                AppIcons.chevronRight,
                size: 16,
                color: AppColors.accentDefault,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
