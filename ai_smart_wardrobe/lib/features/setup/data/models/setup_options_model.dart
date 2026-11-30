import '../../domain/entities/style_option_entity.dart';

class StyleOptionModel extends StyleOptionEntity {
  const StyleOptionModel({
    required super.id,
    required super.title,
    required super.subtitle,
    required super.imagePath,
  });

  factory StyleOptionModel.fromJson(Map<String, dynamic> json) =>
      StyleOptionModel(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        imagePath: json['image_path'] as String,
      );
}

class ColorOptionModel extends ColorOptionEntity {
  const ColorOptionModel({
    required super.id,
    required super.name,
    required super.argb,
  });

  /// Accepts `#RRGGBB`.
  factory ColorOptionModel.fromJson(Map<String, dynamic> json) {
    final hex = (json['hex'] as String).replaceFirst('#', '');
    return ColorOptionModel(
      id: json['id'] as String,
      name: json['name'] as String,
      argb: int.parse('FF$hex', radix: 16),
    );
  }
}
