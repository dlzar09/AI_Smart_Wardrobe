import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/outfit_entity.dart';

/// "Why it scores 94": badge plus one bar per factor with a short note.
class ScoreBreakdownCard extends StatelessWidget {
  const ScoreBreakdownCard({super.key, required this.outfit});

  final OutfitEntity outfit;

  @override
  Widget build(BuildContext context) {
    final verdict = outfit.score >= 85
        ? ('Great match', BadgeTone.success)
        : outfit.score >= 70
            ? ('Good match', BadgeTone.accent)
            : ('Could be better', BadgeTone.neutral);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Why it scores ${outfit.score}',
                  style: AppTextStyles.titleSmall,
                ),
              ),
              StatusBadge(
                label: verdict.$1,
                tone: verdict.$2,
                icon: AppIcons.check,
              ),
            ],
          ),
          for (final line in outfit.breakdown) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: Text(line.label, style: AppTextStyles.bodyMedium)),
                Text(
                  '${line.value}',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: line.value >= 85
                        ? AppColors.statusSuccess
                        : AppColors.textAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s6),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: LinearProgressIndicator(
                value: line.value / 100,
                minHeight: 6,
                color: line.value >= 85
                    ? AppColors.statusSuccess
                    : AppColors.accentDefault,
                backgroundColor: AppColors.bgMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.s6),
            Text(
              line.note,
              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
