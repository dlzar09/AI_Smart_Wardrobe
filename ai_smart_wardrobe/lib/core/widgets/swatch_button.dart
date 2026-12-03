import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text_styles.dart';

/// Color Swatch: 56px ring around a 44px color dot; selected adds an ink ring
/// and darkens the label. [argb] is garment data, not a theme token.
class SwatchButton extends StatelessWidget {
  const SwatchButton({
    super.key,
    required this.name,
    required this.argb,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final int argb;
  final bool selected;
  final VoidCallback onTap;

  static const double width = 64;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: width,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AppColors.borderStrong : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Container(
                  width: selected ? 44 : 46,
                  height: selected ? 44 : 46,
                  decoration: BoxDecoration(
                    color: Color(argb),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.visible,
                softWrap: false,
                style: AppTextStyles.labelSmall.copyWith(
                  color:
                      selected ? AppColors.textPrimary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
