import 'package:equatable/equatable.dart';

import '../../../setup/domain/entities/style_preferences_entity.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../../weather/domain/entities/weather_entity.dart';
import 'occasion.dart';

/// Everything the stylist needs to build an outfit.
class OutfitRequest extends Equatable {
  const OutfitRequest({
    required this.occasion,
    required this.weather,
    required this.wardrobe,
    this.when,
    this.context,
    this.dressCode = DressCode.notSure,
    this.preferences = const StylePreferencesEntity(),
    this.attempt = 0,
    this.relaxDressCode = false,
    this.evening = false,
    this.comfortOffset = 0,
  });

  final Occasion occasion;
  final WeatherEntity weather;
  final List<ClothingItemEntity> wardrobe;

  /// When it will be worn (weekday rules); defaults to now.
  final DateTime? when;

  /// Label such as "Tonight · 7:30 PM".
  final String? context;
  final DressCode dressCode;
  final StylePreferencesEntity preferences;

  /// 0 = best match; each "Try another" / "Regenerate" asks for the next.
  final int attempt;

  /// "Allow near-matches": relax the dress code by one level.
  final bool relaxDressCode;

  /// Plans after dark use the evening temperature.
  final bool evening;

  /// From "How do you usually feel?": −3 runs cold, +3 runs warm.
  final int comfortOffset;

  double get targetFormality {
    final code = dressCode.formality;
    final base = code > 0 ? code : occasion.formality;
    return relaxDressCode ? base - 1 : base;
  }

  /// The temperature the outfit has to handle.
  int get feltTemperature =>
      (evening ? weather.evening : weather.temperature) + comfortOffset;

  OutfitRequest copyWith({int? attempt, bool? relaxDressCode}) => OutfitRequest(
        occasion: occasion,
        weather: weather,
        wardrobe: wardrobe,
        when: when,
        context: context,
        dressCode: dressCode,
        preferences: preferences,
        attempt: attempt ?? this.attempt,
        relaxDressCode: relaxDressCode ?? this.relaxDressCode,
        evening: evening,
        comfortOffset: comfortOffset,
      );

  @override
  List<Object?> get props => [
        occasion,
        weather,
        wardrobe,
        when,
        context,
        dressCode,
        preferences,
        attempt,
        relaxDressCode,
        evening,
        comfortOffset,
      ];
}
