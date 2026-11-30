import '../../domain/entities/style_preferences_entity.dart';

class StylePreferencesModel extends StylePreferencesEntity {
  const StylePreferencesModel({
    super.styleIds,
    super.favoriteColorIds,
    super.avoidColors,
    super.useDeviceLocation,
    super.city,
  });

  factory StylePreferencesModel.fromEntity(StylePreferencesEntity entity) =>
      StylePreferencesModel(
        styleIds: entity.styleIds,
        favoriteColorIds: entity.favoriteColorIds,
        avoidColors: entity.avoidColors,
        useDeviceLocation: entity.useDeviceLocation,
        city: entity.city,
      );

  factory StylePreferencesModel.fromJson(Map<String, dynamic> json) =>
      StylePreferencesModel(
        styleIds: List<String>.from(json['style_ids'] as List? ?? const []),
        favoriteColorIds:
            List<String>.from(json['favorite_color_ids'] as List? ?? const []),
        avoidColors:
            List<String>.from(json['avoid_colors'] as List? ?? const []),
        useDeviceLocation: json['use_device_location'] as bool? ?? false,
        city: json['city'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'style_ids': styleIds,
        'favorite_color_ids': favoriteColorIds,
        'avoid_colors': avoidColors,
        'use_device_location': useDeviceLocation,
        'city': city,
      };
}
