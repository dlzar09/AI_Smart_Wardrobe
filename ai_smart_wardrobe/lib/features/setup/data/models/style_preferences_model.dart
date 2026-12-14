import '../../domain/entities/style_preferences_entity.dart';

class StylePreferencesModel extends StylePreferencesEntity {
  const StylePreferencesModel({
    super.styleIds,
    super.favoriteColorIds,
    super.avoidColors,
    super.useDeviceLocation,
    super.city,
    super.fit,
    super.flatShoesOnWeekdays,
    super.avoidWoolNextToSkin,
  });

  factory StylePreferencesModel.fromEntity(StylePreferencesEntity entity) =>
      StylePreferencesModel(
        styleIds: entity.styleIds,
        favoriteColorIds: entity.favoriteColorIds,
        avoidColors: entity.avoidColors,
        useDeviceLocation: entity.useDeviceLocation,
        city: entity.city,
        fit: entity.fit,
        flatShoesOnWeekdays: entity.flatShoesOnWeekdays,
        avoidWoolNextToSkin: entity.avoidWoolNextToSkin,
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
        fit: PreferredFit.values.firstWhere(
          (f) => f.name == json['fit'],
          orElse: () => PreferredFit.regular,
        ),
        flatShoesOnWeekdays: json['flat_shoes_on_weekdays'] as bool? ?? false,
        avoidWoolNextToSkin: json['avoid_wool_next_to_skin'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'style_ids': styleIds,
        'favorite_color_ids': favoriteColorIds,
        'avoid_colors': avoidColors,
        'use_device_location': useDeviceLocation,
        'city': city,
        'fit': fit.name,
        'flat_shoes_on_weekdays': flatShoesOnWeekdays,
        'avoid_wool_next_to_skin': avoidWoolNextToSkin,
      };
}
