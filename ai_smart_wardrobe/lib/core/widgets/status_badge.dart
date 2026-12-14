import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text_styles.dart';
import 'app_icon.dart';

enum BadgeTone { success, accent, neutral }

/// Badge: "✓ Ready", "✨ 91%", "Skipped".
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = BadgeTone.success,
    this.icon,
  });

  final String label;
  final BadgeTone tone;
  final AppIcons? icon;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      BadgeTone.success => (AppColors.statusSuccessSubtle, AppColors.statusSuccess),
      BadgeTone.accent => (AppColors.accentSubtle, AppColors.textAccent),
      BadgeTone.neutral => (AppColors.bgSubtle, AppColors.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: AppSpacing.s4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppIcon(icon!, size: 13, color: foreground),
            const SizedBox(width: AppSpacing.s4),
          ],
          Text(label, style: AppTextStyles.labelSmall.copyWith(color: foreground)),
        ],
      ),
    );
  }
}
