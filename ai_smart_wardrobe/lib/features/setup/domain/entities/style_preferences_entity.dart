import 'package:equatable/equatable.dart';

/// What the user chose during the four-step personalisation.
class StylePreferencesEntity extends Equatable {
  const StylePreferencesEntity({
    this.styleIds = const [],
    this.favoriteColorIds = const [],
    this.avoidColors = const [],
    this.useDeviceLocation = false,
    this.city,
  });

  /// Up to [maxStyles] style ids.
  final List<String> styleIds;
  final List<String> favoriteColorIds;
  final List<String> avoidColors;

  /// Allowed in step 3; only the city is ever used, never precise history.
  final bool useDeviceLocation;

  /// Entered manually when location access is not granted.
  final String? city;

  static const int maxStyles = 3;

  @override
  List<Object?> get props =>
      [styleIds, favoriteColorIds, avoidColors, useDeviceLocation, city];
}
