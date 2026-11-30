import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../domain/entities/style_option_entity.dart';

/// Style Card: multi-select tile with photo, title and description.
/// Selected = 2px ink border and a check badge on the photo.
class StyleCard extends StatelessWidget {
  const StyleCard({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final StyleOptionEntity option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${option.title}. ${option.subtitle}',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.fromLTRB(
            selected ? 5 : 6,
            selected ? 5 : 6,
            selected ? 5 : 6,
            selected ? 11 : 12,
          ),
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: selected ? AppColors.borderStrong : AppColors.borderSubtle,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 132,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: ColoredBox(
                        color: AppColors.bgImage,
                        child: Image.asset(option.imagePath, fit: BoxFit.cover),
                      ),
                    ),
                    if (selected)
                      Positioned(
                        top: 10,
                        right: 5.5,
                        child: Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AppColors.actionPrimary,
                            shape: BoxShape.circle,
                          ),
                          child: const AppIcon(
                            AppIcons.check,
                            size: 16,
                            color: AppColors.iconInverse,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(option.title, style: AppTextStyles.labelLarge),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      option.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
