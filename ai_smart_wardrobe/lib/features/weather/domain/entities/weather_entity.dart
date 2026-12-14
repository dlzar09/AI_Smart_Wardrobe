import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_assets.dart';

enum WeatherCondition {
  sunny('Sunny', AppIcons.sun),
  clear('Clear', AppIcons.moon),
  partlyCloudy('Partly cloudy', AppIcons.cloudSun),
  cloudy('Cloudy', AppIcons.cloudSun),
  rain('Light rain', AppIcons.cloudRain);

  const WeatherCondition(this.label, this.icon);

  final String label;
  final AppIcons icon;
}

/// One day's forecast for a city. Temperatures are °C.
class WeatherEntity extends Equatable {
  const WeatherEntity({
    required this.city,
    required this.date,
    required this.temperature,
    required this.high,
    required this.low,
    required this.evening,
    required this.condition,
    required this.rainChance,
    required this.windKmh,
  });

  final String city;
  final DateTime date;

  /// Now (or the morning, for future days).
  final int temperature;
  final int high;
  final int low;

  /// Around 10 PM, for evening plans.
  final int evening;
  final WeatherCondition condition;

  /// 0–100.
  final int rainChance;
  final int windKmh;

  /// "Partly cloudy · Paris"
  String get summary => '${condition.label} · $city';

  bool get rainy => rainChance >= 40;

  @override
  List<Object?> get props =>
      [city, date, temperature, high, low, evening, condition, rainChance, windKmh];
}

/// Display preferences from Profile → Weather & location.
enum TemperatureUnit { celsius, fahrenheit }

extension TemperatureFormat on int {
  /// "14°" or "57°".
  String degrees(TemperatureUnit unit) => unit == TemperatureUnit.celsius
      ? '$this°'
      : '${(this * 9 / 5 + 32).round()}°';
}
