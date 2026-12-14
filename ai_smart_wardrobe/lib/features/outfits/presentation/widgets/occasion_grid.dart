import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../domain/entities/occasion.dart';

/// 3-column grid of occasion cards; the selected one is ink-filled.
class OccasionGrid extends StatelessWidget {
  const OccasionGrid({super.key, required this.selected, required this.onSelected});

  final Occasion? selected;
  final ValueChanged<Occasion> onSelected;

  @override
  Widget build(BuildContext context) {
    const occasions = Occasion.values;
    return Column(
      children: [
        for (var r = 0; r * 3 < occasions.length; r++) ...[
          if (r > 0) const SizedBox(height: AppSpacing.s10),
          SizedBox(
            height: 108,
            child: Row(
              children: [
                for (var c = 0; c < 3; c++) ...[
                  if (c > 0) const SizedBox(width: AppSpacing.s10),
                  Expanded(
                    child: r * 3 + c < occasions.length
                        ? _OccasionCard(
                            occasion: occasions[r * 3 + c],
                            selected: occasions[r * 3 + c] == selected,
                            onTap: () => onSelected(occasions[r * 3 + c]),
                          )
                        : const SizedBox(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _OccasionCard extends StatelessWidget {
  const _OccasionCard({
    required this.occasion,
    required this.selected,
    required this.onTap,
  });

  final Occasion occasion;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? AppColors.bgInverse : AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: selected ? AppColors.bgInverse : AppColors.borderSubtle,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.18)
                      : AppColors.bgSubtle,
                  shape: BoxShape.circle,
                ),
                child: AppIcon(
                  occasion.icon,
                  size: 18,
                  color: selected ? AppColors.iconInverse : AppColors.iconPrimary,
                ),
              ),
              Text(
                occasion.label,
                maxLines: 2,
                style: AppTextStyles.bodyMedium.copyWith(
                  height: 1.2,
                  color: selected ? AppColors.textInverse : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
