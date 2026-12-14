import 'package:equatable/equatable.dart';

import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import 'occasion.dart';

/// One row of "Why it scores 94".
class ScoreLine extends Equatable {
  const ScoreLine({required this.label, required this.value, required this.note});

  final String label;

  /// 0–100.
  final int value;
  final String note;

  @override
  List<Object?> get props => [label, value, note];
}

/// A complete look built from the user's own pieces.
class OutfitEntity extends Equatable {
  const OutfitEntity({
    required this.id,
    required this.title,
    required this.occasion,
    required this.items,
    required this.score,
    required this.explanation,
    this.context,
    this.breakdown = const [],
  });

  final String id;
  final String title;
  final Occasion occasion;

  /// "Studio visit, 10 AM" or "Tonight · 7:30 PM"; falls back to the
  /// occasion's label.
  final String? context;
  final List<ClothingItemEntity> items;

  /// Suitability 0–100 (Match Score ring).
  final int score;

  /// The stylist's reasoning, shown next to the sparkles icon.
  final String explanation;
  final List<ScoreLine> breakdown;

  String get label => context ?? occasion.label;

  /// Short line under titles: "Date night · 5 pieces".
  String get summary => '${occasion.label} · ${items.length} '
      '${items.length == 1 ? 'piece' : 'pieces'}';

  OutfitEntity copyWith({
    String? id,
    String? title,
    String? Function()? context,
    List<ClothingItemEntity>? items,
    int? score,
    String? explanation,
    List<ScoreLine>? breakdown,
  }) =>
      OutfitEntity(
        id: id ?? this.id,
        title: title ?? this.title,
        occasion: occasion,
        context: context != null ? context() : this.context,
        items: items ?? this.items,
        score: score ?? this.score,
        explanation: explanation ?? this.explanation,
        breakdown: breakdown ?? this.breakdown,
      );

  @override
  List<Object?> get props =>
      [id, title, occasion, context, items, score, explanation, breakdown];
}

/// A piece ranked for swapping in or adding, with the resulting match.
class ScoredItem extends Equatable {
  const ScoredItem({required this.item, required this.score, this.isCurrent = false});

  final ClothingItemEntity item;

  /// Outfit match (0–100) with this piece in place.
  final int score;
  final bool isCurrent;

  @override
  List<Object?> get props => [item, score, isCurrent];
}

/// Label shown on a tile inside an outfit ("Top", "Layer", "Jewelry").
String outfitRole(ClothingItemEntity item) {
  switch (item.category) {
    case ClothingCategory.tops:
    case ClothingCategory.knitwear:
      return 'Top';
    case ClothingCategory.bottoms:
      return 'Bottom';
    case ClothingCategory.outerwear:
      return 'Layer';
    case ClothingCategory.dresses:
      return 'Dress';
    case ClothingCategory.shoes:
      return 'Shoes';
    case ClothingCategory.accessories:
      return switch (item.subcategory) {
        'Earrings' || 'Necklace' || 'Bracelet' => 'Jewelry',
        'Bag' => 'Bag',
        'Watch' => 'Watch',
        'Belt' => 'Belt',
        'Sunglasses' => 'Sunglasses',
        _ => 'Accessory',
      };
  }
}
