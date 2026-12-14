import '../../../outfits/data/models/outfit_model.dart';
import '../../../outfits/domain/entities/occasion.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../domain/entities/event_entity.dart';

abstract final class EventModel {
  static Map<String, dynamic> toJson(EventEntity e) => {
        'id': e.id,
        'name': e.name,
        'occasion': e.occasion.name,
        'start': e.start.toIso8601String(),
        'end': e.end?.toIso8601String(),
        'location': e.location,
        'dress_code': e.dressCode.name,
        'remind': e.remind,
        'outfit': e.outfit == null ? null : OutfitModel.toJson(e.outfit!),
        'planned_at': e.plannedAt?.toIso8601String(),
      };

  static EventEntity fromJson(
    Map<String, dynamic> json,
    Map<String, ClothingItemEntity> wardrobe,
  ) {
    final outfitJson = json['outfit'] as Map<String, dynamic>?;
    return EventEntity(
      id: json['id'] as String,
      name: json['name'] as String,
      occasion: Occasion.values.firstWhere(
        (o) => o.name == json['occasion'],
        orElse: () => Occasion.somethingElse,
      ),
      start: DateTime.parse(json['start'] as String),
      end: json['end'] == null ? null : DateTime.parse(json['end'] as String),
      location: json['location'] as String?,
      dressCode: DressCode.values.firstWhere(
        (d) => d.name == json['dress_code'],
        orElse: () => DressCode.notSure,
      ),
      remind: json['remind'] as bool? ?? true,
      outfit: outfitJson == null ? null : OutfitModel.fromJson(outfitJson, wardrobe),
      plannedAt: json['planned_at'] == null
          ? null
          : DateTime.parse(json['planned_at'] as String),
    );
  }
}
