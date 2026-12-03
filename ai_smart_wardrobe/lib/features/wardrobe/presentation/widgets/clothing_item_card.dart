import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/item_image.dart';
import '../../domain/entities/clothing_item_entity.dart';

/// Clothing Card: photo with favorite toggle (and a "Worn N×" tag when worn
/// this week), then name and "Category · Color".
class ClothingItemCard extends StatelessWidget {
  const ClothingItemCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onFavorite,
  });

  final ClothingItemEntity item;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  /// Image height relative to card width (212 / 170.5 in the design).
  static const double imageRatio = 1.243;

  bool get _wornThisWeek =>
      item.lastWorn != null &&
      DateTime.now().difference(item.lastWorn!).inDays < 7 &&
      item.timesWorn > 0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: item.name,
      child: GestureDetector(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: constraints.maxWidth * imageRatio,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ItemImage(
                      item.imagePath,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: FavoriteButton(
                        isFavorite: item.isFavorite,
                        onTap: onFavorite,
                        size: 32,
                      ),
                    ),
                    if (_wornThisWeek)
                      Positioned(
                        left: 10,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: AppSpacing.s4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.bgSurface.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: Text(
                            'Worn ${item.timesWorn}×',
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.textSecondary),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleSmall
                    .copyWith(fontWeight: FontWeight.w400),
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(
                item.summary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// White round heart button; filled clay when favorited.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onTap,
    this.size = 40,
  });

  final bool isFavorite;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: isFavorite,
      label: isFavorite ? 'Remove from favorites' : 'Add to favorites',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.bgSurface,
            shape: BoxShape.circle,
          ),
          child: AppIcon(
            isFavorite ? AppIcons.heartFilled : AppIcons.heart,
            size: size * 0.55,
            color: isFavorite ? AppColors.accentDefault : AppColors.iconPrimary,
          ),
        ),
      ),
    );
  }
}
