import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/dashed_border.dart';
import '../../../../core/widgets/item_image.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../domain/entities/outfit_entity.dart';

/// Outfit pieces in a 3-column grid: photo, role label ("Top", "Layer") and a
/// swap button; a dashed "Add" tile at the end.
class OutfitPieceGrid extends StatelessWidget {
  const OutfitPieceGrid({
    super.key,
    required this.items,
    this.onSwap,
    this.onAdd,
    this.onTapItem,
    this.tileHeight = 140,
  });

  final List<ClothingItemEntity> items;
  final ValueChanged<ClothingItemEntity>? onSwap;
  final VoidCallback? onAdd;
  final ValueChanged<ClothingItemEntity>? onTapItem;
  final double tileHeight;

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      for (final item in items)
        _PieceTile(
          item: item,
          onSwap: onSwap == null ? null : () => onSwap!(item),
          onTap: onTapItem == null ? null : () => onTapItem!(item),
        ),
      if (onAdd != null) _AddTile(onTap: onAdd!),
    ];
    return Column(
      children: [
        for (var r = 0; r * 3 < tiles.length; r++) ...[
          if (r > 0) const SizedBox(height: AppSpacing.s10),
          SizedBox(
            height: tileHeight,
            child: Row(
              children: [
                for (var c = 0; c < 3; c++) ...[
                  if (c > 0) const SizedBox(width: AppSpacing.s10),
                  Expanded(
                    child: r * 3 + c < tiles.length
                        ? tiles[r * 3 + c]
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

class _PieceTile extends StatelessWidget {
  const _PieceTile({required this.item, this.onSwap, this.onTap});

  final ClothingItemEntity item;
  final VoidCallback? onSwap;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ItemImage(item.imagePath, borderRadius: BorderRadius.circular(AppRadius.lg)),
          if (onSwap != null)
            Positioned(
              top: 8,
              right: 8,
              child: Semantics(
                button: true,
                label: 'Replace ${outfitRole(item).toLowerCase()}',
                child: GestureDetector(
                  onTap: onSwap,
                  child: Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.bgSurface,
                      shape: BoxShape.circle,
                    ),
                    child: const AppIcon(AppIcons.swap, size: 16),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.bgSurface,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(outfitRole(item), style: AppTextStyles.labelSmall),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DashedBorder(
        radius: AppRadius.lg,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.bgImage,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppIcon(AppIcons.plus, color: AppColors.iconSecondary),
              const SizedBox(height: AppSpacing.s4),
              Text(
                'Add',
                style:
                    AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
