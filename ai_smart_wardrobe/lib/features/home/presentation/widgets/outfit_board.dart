import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/dashed_border.dart';
import '../../../../core/widgets/item_image.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';

/// 3×2 grid of real wardrobe photos. Extra pieces collapse into a "+N more"
/// tile; spare slots become an "Add" tile.
class OutfitBoard extends StatelessWidget {
  const OutfitBoard({super.key, required this.items, this.onAdd});

  final List<ClothingItemEntity> items;
  final VoidCallback? onAdd;

  static const int _slots = 6;
  static const double _tileHeight = 132;

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[];
    final overflow = items.length > _slots;
    final shown = overflow ? _slots - 1 : items.length;

    for (var i = 0; i < shown; i++) {
      tiles.add(
        ItemImage(
          items[i].imagePath,
          borderRadius: BorderRadius.circular(16),
        ),
      );
    }
    if (overflow) {
      tiles.add(
        _MoreTile(
          imagePath: items[_slots - 1].imagePath,
          extra: items.length - shown,
        ),
      );
    } else if (tiles.length < _slots) {
      tiles.add(_AddTile(onTap: onAdd));
    }

    final rows = <Widget>[];
    for (var r = 0; r * 3 < tiles.length; r++) {
      final rowTiles = tiles.skip(r * 3).take(3).toList();
      rows.add(
        SizedBox(
          height: _tileHeight,
          child: Row(
            children: [
              for (var c = 0; c < 3; c++) ...[
                if (c > 0) const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: c < rowTiles.length ? rowTiles[c] : const SizedBox(),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.s8),
          rows[i],
        ],
      ],
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({required this.imagePath, required this.extra});

  final String imagePath;
  final int extra;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Stack(
      fit: StackFit.expand,
      children: [
        ItemImage(imagePath, borderRadius: radius),
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0x80120F0D),
            borderRadius: radius,
          ),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '+$extra',
              style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
            ),
            Text(
              'more',
              style: AppTextStyles.caption.copyWith(color: Colors.white),
            ),
          ],
        ),
      ],
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DashedBorder(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.bgImage,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppIcon(AppIcons.plus, color: AppColors.iconSecondary),
              const SizedBox(height: AppSpacing.s4),
              Text(
                'Add',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
