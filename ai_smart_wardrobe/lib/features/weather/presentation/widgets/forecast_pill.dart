import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';

/// White pill: weather icon, bold temperature, muted detail
/// ("14° → 11° Clear · light breeze").
class ForecastPill extends StatelessWidget {
  const ForecastPill({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
  });

  final AppIcons icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(icon),
          const SizedBox(width: AppSpacing.s8),
          Text(title, style: AppTextStyles.labelLarge),
          const SizedBox(width: AppSpacing.s8),
          Flexible(
            child: Text(
              detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Muted pill with a clock: "Tonight · 7:30 PM".
class TimePill extends StatelessWidget {
  const TimePill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.bgSubtle,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppIcon(AppIcons.clock, size: 15, color: AppColors.iconSecondary),
          const SizedBox(width: AppSpacing.s6),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// "light breeze", "still", "windy".
String windWords(int kmh) => kmh < 8
    ? 'still'
    : kmh < 20
        ? 'light breeze'
        : 'windy';
