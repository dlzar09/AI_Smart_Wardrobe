import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../domain/entities/occasion.dart';
import '../../domain/entities/outfit_entity.dart';

/// Stores an outfit by item ids; pieces are looked up in the wardrobe when
/// it is read back, so edits to a piece show up everywhere.
abstract final class OutfitModel {
  static Map<String, dynamic> toJson(OutfitEntity o) => {
        'id': o.id,
        'title': o.title,
        'occasion': o.occasion.name,
        'context': o.context,
        'item_ids': [for (final i in o.items) i.id],
        'score': o.score,
        'explanation': o.explanation,
        'breakdown': [
          for (final l in o.breakdown)
            {'label': l.label, 'value': l.value, 'note': l.note},
        ],
      };

  /// `null` when none of its pieces are still in the wardrobe.
  static OutfitEntity? fromJson(
    Map<String, dynamic> json,
    Map<String, ClothingItemEntity> wardrobe,
  ) {
    final items = [
      for (final id in json['item_ids'] as List? ?? const [])
        ?wardrobe[id as String],
    ];
    if (items.isEmpty) return null;
    return OutfitEntity(
      id: json['id'] as String,
      title: json['title'] as String,
      occasion: Occasion.values.firstWhere(
        (o) => o.name == json['occasion'],
        orElse: () => Occasion.everyday,
      ),
      context: json['context'] as String?,
      items: items,
      score: json['score'] as int? ?? 0,
      explanation: json['explanation'] as String? ?? '',
      breakdown: [
        for (final l in json['breakdown'] as List? ?? const [])
          ScoreLine(
            label: l['label'] as String,
            value: l['value'] as int,
            note: l['note'] as String,
          ),
      ],
    );
  }
}
