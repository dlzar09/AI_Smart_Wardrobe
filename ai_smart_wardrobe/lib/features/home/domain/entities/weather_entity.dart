import 'package:equatable/equatable.dart';

enum WeatherCondition {
  sunny('Sunny'),
  partlyCloudy('Partly cloudy'),
  cloudy('Cloudy'),
  rain('Rain');

  const WeatherCondition(this.label);

  final String label;
}

class WeatherEntity extends Equatable {
  const WeatherEntity({
    required this.city,
    required this.temperature,
    required this.high,
    required this.condition,
    required this.rainChance,
  });

  final String city;

  /// Current temperature, °C.
  final int temperature;

  /// Today's high, °C.
  final int high;
  final WeatherCondition condition;

  /// 0–100.
  final int rainChance;

  /// "Partly cloudy · Paris"
  String get summary => '${condition.label} · $city';

  bool get needsLayers => temperature < 18;

  @override
  List<Object?> get props => [city, temperature, high, condition, rainChance];
}
