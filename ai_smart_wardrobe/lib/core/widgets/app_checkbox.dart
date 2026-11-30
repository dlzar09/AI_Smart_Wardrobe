import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import 'app_icon.dart';

/// 22px checkbox; checked = ink fill with a white check.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: value ? AppColors.actionPrimary : AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.xs),
            border: value
                ? null
                : Border.all(color: AppColors.borderDefault, width: 1.5),
          ),
          child: value
              ? const AppIcon(
                  AppIcons.check,
                  size: 16,
                  color: AppColors.iconInverse,
                )
              : null,
        ),
      ),
    );
  }
}
