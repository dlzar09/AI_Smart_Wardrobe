import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../domain/entities/clothing_item_entity.dart';

/// Scrollable category tabs with counts and an ink underline on the active
/// tab, above a hairline.
class CategoryTabs extends StatelessWidget {
  const CategoryTabs({
    super.key,
    required this.categories,
    required this.selected,
    required this.countFor,
    required this.onSelected,
  });

  final List<ClothingCategory> categories;
  final ClothingCategory? selected;
  final int Function(ClothingCategory?) countFor;
  final ValueChanged<ClothingCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final tabs = <ClothingCategory?>[null, ...categories];
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          itemCount: tabs.length,
          separatorBuilder: (_, _) => const SizedBox(width: 22),
          itemBuilder: (context, index) {
            final category = tabs[index];
            final active = category == selected;
            return Semantics(
              selected: active,
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(category),
                child: Container(
                  padding: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: active ? AppColors.borderStrong : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                  alignment: Alignment.bottomCenter,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        category?.label ?? 'All',
                        style: AppTextStyles.titleSmall.copyWith(
                          fontSize: 17,
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.w500,
                          color: active
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s6),
                      Text(
                        '${countFor(category)}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: active
                              ? AppColors.textAccent
                              : AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
