import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../domain/entities/clothing_item_entity.dart';
import 'clothing_item_card.dart';

/// Two-column grid of [ClothingItemCard]s as a sliver.
class ClothingGrid extends StatelessWidget {
  const ClothingGrid({
    super.key,
    required this.items,
    required this.onFavorite,
  });

  final List<ClothingItemEntity> items;
  final ValueChanged<ClothingItemEntity> onFavorite;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          const gap = AppSpacing.s12;
          final cardWidth = (constraints.crossAxisExtent - gap) / 2;
          // Photo + 8 + name (22) + 2 + subtitle (18).
          final cardHeight = cardWidth * ClothingItemCard.imageRatio + 50;
          return SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: gap,
              mainAxisSpacing: AppSpacing.s20,
              mainAxisExtent: cardHeight,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = items[index];
                return ClothingItemCard(
                  item: item,
                  onTap: () => context.push(AppRoutes.item(item.id)),
                  onFavorite: () => onFavorite(item),
                );
              },
              childCount: items.length,
            ),
          );
        },
      ),
    );
  }
}
