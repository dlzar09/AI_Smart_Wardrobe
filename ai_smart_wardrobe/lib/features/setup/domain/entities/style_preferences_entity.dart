import 'package:equatable/equatable.dart';

/// Profile → Style preferences → Preferred fit.
enum PreferredFit { relaxed, regular, tailored }

/// What the user chose during the four-step personalisation.
class StylePreferencesEntity extends Equatable {
  const StylePreferencesEntity({
    this.styleIds = const [],
    this.favoriteColorIds = const [],
    this.avoidColors = const [],
    this.useDeviceLocation = false,
    this.city,
    this.fit = PreferredFit.regular,
    this.flatShoesOnWeekdays = false,
    this.avoidWoolNextToSkin = false,
  });

  /// Up to [maxStyles] style ids.
  final List<String> styleIds;
  final List<String> favoriteColorIds;
  final List<String> avoidColors;

  /// Allowed in step 3; only the city is ever used, never precise history.
  final bool useDeviceLocation;

  /// Entered manually when location access is not granted.
  final String? city;

  final PreferredFit fit;

  /// Comfort & habits: the stylist skips heels Monday–Friday.
  final bool flatShoesOnWeekdays;

  /// Comfort & habits: wool knits get a layer underneath.
  final bool avoidWoolNextToSkin;

  static const int maxStyles = 3;

  StylePreferencesEntity copyWith({
    List<String>? styleIds,
    List<String>? favoriteColorIds,
    List<String>? avoidColors,
    bool? useDeviceLocation,
    String? Function()? city,
    PreferredFit? fit,
    bool? flatShoesOnWeekdays,
    bool? avoidWoolNextToSkin,
  }) =>
      StylePreferencesEntity(
        styleIds: styleIds ?? this.styleIds,
        favoriteColorIds: favoriteColorIds ?? this.favoriteColorIds,
        avoidColors: avoidColors ?? this.avoidColors,
        useDeviceLocation: useDeviceLocation ?? this.useDeviceLocation,
        city: city != null ? city() : this.city,
        fit: fit ?? this.fit,
        flatShoesOnWeekdays: flatShoesOnWeekdays ?? this.flatShoesOnWeekdays,
        avoidWoolNextToSkin: avoidWoolNextToSkin ?? this.avoidWoolNextToSkin,
      );

  @override
  List<Object?> get props => [
        styleIds,
        favoriteColorIds,
        avoidColors,
        useDeviceLocation,
        city,
        fit,
        flatShoesOnWeekdays,
        avoidWoolNextToSkin,
      ];
}
