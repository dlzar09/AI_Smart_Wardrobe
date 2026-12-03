import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text_styles.dart';
import 'app_icon.dart';

enum AppChipSize {
  /// 12px label (setup "colors to avoid").
  small,

  /// 14px label (filters, edit forms).
  medium,
}

/// Chip: filters, occasions, tags. Selected = ink fill. [removable] adds a
/// leading × (active filter chips on the search results).
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.size = AppChipSize.small,
    this.removable = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final AppChipSize size;
  final bool removable;

  @override
  Widget build(BuildContext context) {
    final medium = size == AppChipSize.medium;
    final foreground =
        selected ? AppColors.textOnPrimary : AppColors.textPrimary;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.actionPrimary : AppColors.bgSurface,
        shape: StadiumBorder(
          side: selected
              ? BorderSide.none
              : const BorderSide(color: AppColors.borderDefault),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 32,
            padding: EdgeInsets.symmetric(
              horizontal: medium ? 14 : AppSpacing.s12,
            ),
            // widthFactor keeps the chip as wide as its label.
            child: Center(
              widthFactor: 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (removable) ...[
                    AppIcon(AppIcons.close, size: 14, color: foreground),
                    const SizedBox(width: AppSpacing.s6),
                  ],
                  Text(
                    label,
                    style: (medium
                            ? AppTextStyles.labelMedium
                            : AppTextStyles.labelSmall)
                        .copyWith(color: foreground),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
