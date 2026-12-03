import 'package:equatable/equatable.dart';

import '../../../wardrobe/domain/entities/clothing_item_entity.dart';

/// A complete look built from the user's own pieces.
class OutfitEntity extends Equatable {
  const OutfitEntity({
    required this.title,
    required this.occasion,
    required this.items,
    required this.score,
    required this.explanation,
  });

  final String title;

  /// "Everyday", "Studio visit, 10 AM", …
  final String occasion;
  final List<ClothingItemEntity> items;

  /// Suitability 0–100 (Match Score ring).
  final int score;

  /// The AI's reasoning, shown next to the sparkles icon.
  final String explanation;

  @override
  List<Object?> get props => [title, occasion, items, score, explanation];
}
