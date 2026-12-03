import 'package:equatable/equatable.dart';

/// Wardrobe categories, in the order the category tabs show them.
enum ClothingCategory {
  tops('Tops'),
  knitwear('Knitwear'),
  bottoms('Bottoms'),
  outerwear('Outerwear'),
  dresses('Dresses'),
  shoes('Shoes'),
  accessories('Accessories');

  const ClothingCategory(this.label);

  final String label;
}

enum Season {
  spring('Spring'),
  summer('Summer'),
  autumn('Autumn'),
  winter('Winter');

  const Season(this.label);

  final String label;
}

/// One piece of clothing in the user's wardrobe.
class ClothingItemEntity extends Equatable {
  const ClothingItemEntity({
    required this.id,
    required this.name,
    required this.category,
    required this.imagePath,
    required this.addedAt,
    this.subcategory,
    this.colorName,
    this.colorArgb,
    this.fabric,
    this.pattern,
    this.brand,
    this.seasons = const [],
    this.occasions = const [],
    this.isFavorite = false,
    this.timesWorn = 0,
    this.lastWorn,
    this.price,
    this.aiTagged = false,
  });

  final String id;
  final String name;
  final ClothingCategory category;

  /// `assets/...` for bundled photos, a file path on mobile, or a `data:` URI
  /// on web.
  final String imagePath;
  final DateTime addedAt;

  /// Finer type, e.g. "Sweater" or "Long coat".
  final String? subcategory;
  final String? colorName;

  /// Swatch value for [colorName] (data, not a theme token).
  final int? colorArgb;
  final String? fabric;
  final String? pattern;
  final String? brand;
  final List<Season> seasons;
  final List<String> occasions;
  final bool isFavorite;
  final int timesWorn;
  final DateTime? lastWorn;
  final double? price;

  /// True when the details came from AI analysis rather than manual entry.
  final bool aiTagged;

  /// Price divided by wears; `null` until it has a price and has been worn.
  double? get costPerWear =>
      price == null || timesWorn == 0 ? null : price! / timesWorn;

  /// Short line under the name in grids: "Outerwear · Camel".
  String get summary => [
        subcategory ?? category.label,
        ?colorName,
      ].join(' · ');

  ClothingItemEntity copyWith({
    String? name,
    ClothingCategory? category,
    String? imagePath,
    String? Function()? subcategory,
    String? Function()? colorName,
    int? Function()? colorArgb,
    String? Function()? fabric,
    String? Function()? pattern,
    String? Function()? brand,
    List<Season>? seasons,
    List<String>? occasions,
    bool? isFavorite,
    int? timesWorn,
    DateTime? Function()? lastWorn,
    double? Function()? price,
    bool? aiTagged,
  }) =>
      ClothingItemEntity(
        id: id,
        addedAt: addedAt,
        name: name ?? this.name,
        category: category ?? this.category,
        imagePath: imagePath ?? this.imagePath,
        subcategory: subcategory != null ? subcategory() : this.subcategory,
        colorName: colorName != null ? colorName() : this.colorName,
        colorArgb: colorArgb != null ? colorArgb() : this.colorArgb,
        fabric: fabric != null ? fabric() : this.fabric,
        pattern: pattern != null ? pattern() : this.pattern,
        brand: brand != null ? brand() : this.brand,
        seasons: seasons ?? this.seasons,
        occasions: occasions ?? this.occasions,
        isFavorite: isFavorite ?? this.isFavorite,
        timesWorn: timesWorn ?? this.timesWorn,
        lastWorn: lastWorn != null ? lastWorn() : this.lastWorn,
        price: price != null ? price() : this.price,
        aiTagged: aiTagged ?? this.aiTagged,
      );

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        imagePath,
        addedAt,
        subcategory,
        colorName,
        colorArgb,
        fabric,
        pattern,
        brand,
        seasons,
        occasions,
        isFavorite,
        timesWorn,
        lastWorn,
        price,
        aiTagged,
      ];
}
