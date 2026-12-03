import '../../domain/entities/clothing_item_entity.dart';

class ClothingItemModel extends ClothingItemEntity {
  const ClothingItemModel({
    required super.id,
    required super.name,
    required super.category,
    required super.imagePath,
    required super.addedAt,
    super.subcategory,
    super.colorName,
    super.colorArgb,
    super.fabric,
    super.pattern,
    super.brand,
    super.seasons,
    super.occasions,
    super.isFavorite,
    super.timesWorn,
    super.lastWorn,
    super.price,
    super.aiTagged,
  });

  factory ClothingItemModel.fromEntity(ClothingItemEntity e) =>
      ClothingItemModel(
        id: e.id,
        name: e.name,
        category: e.category,
        imagePath: e.imagePath,
        addedAt: e.addedAt,
        subcategory: e.subcategory,
        colorName: e.colorName,
        colorArgb: e.colorArgb,
        fabric: e.fabric,
        pattern: e.pattern,
        brand: e.brand,
        seasons: e.seasons,
        occasions: e.occasions,
        isFavorite: e.isFavorite,
        timesWorn: e.timesWorn,
        lastWorn: e.lastWorn,
        price: e.price,
        aiTagged: e.aiTagged,
      );

  factory ClothingItemModel.fromJson(Map<String, dynamic> json) =>
      ClothingItemModel(
        id: json['id'] as String,
        name: json['name'] as String,
        category: ClothingCategory.values.byName(json['category'] as String),
        imagePath: json['image_path'] as String,
        addedAt: DateTime.parse(json['added_at'] as String),
        subcategory: json['subcategory'] as String?,
        colorName: json['color_name'] as String?,
        colorArgb: json['color_argb'] as int?,
        fabric: json['fabric'] as String?,
        pattern: json['pattern'] as String?,
        brand: json['brand'] as String?,
        seasons: [
          for (final s in json['seasons'] as List? ?? const [])
            Season.values.byName(s as String),
        ],
        occasions: List<String>.from(json['occasions'] as List? ?? const []),
        isFavorite: json['is_favorite'] as bool? ?? false,
        timesWorn: json['times_worn'] as int? ?? 0,
        lastWorn: json['last_worn'] == null
            ? null
            : DateTime.parse(json['last_worn'] as String),
        price: (json['price'] as num?)?.toDouble(),
        aiTagged: json['ai_tagged'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'image_path': imagePath,
        'added_at': addedAt.toIso8601String(),
        'subcategory': subcategory,
        'color_name': colorName,
        'color_argb': colorArgb,
        'fabric': fabric,
        'pattern': pattern,
        'brand': brand,
        'seasons': [for (final s in seasons) s.name],
        'occasions': occasions,
        'is_favorite': isFavorite,
        'times_worn': timesWorn,
        'last_worn': lastWorn?.toIso8601String(),
        'price': price,
        'ai_tagged': aiTagged,
      };
}
