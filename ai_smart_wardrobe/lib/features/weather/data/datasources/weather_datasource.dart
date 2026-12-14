import '../../domain/entities/weather_entity.dart';

/// Source of forecasts.
abstract class WeatherDataSource {
  Future<WeatherEntity> forecast({required String city, required DateTime date});
}

/// Sample forecasts until a weather API is connected. Today is the design's
/// sample day (14° rising to 16°, partly cloudy, 10% rain); other days vary
/// deterministically by date so the planner shows believable weather.
class SampleWeatherDataSource implements WeatherDataSource {
  @override
  Future<WeatherEntity> forecast({
    required String city,
    required DateTime date,
  }) async {
    final now = DateTime.now();
    final day = DateTime(date.year, date.month, date.day);
    final today = DateTime(now.year, now.month, now.day);
    if (day == today) {
      return WeatherEntity(
        city: city,
        date: day,
        temperature: 14,
        high: 16,
        low: 9,
        evening: 11,
        condition: WeatherCondition.partlyCloudy,
        rainChance: 10,
        windKmh: 12,
      );
    }
    final seed = day.difference(DateTime(2026)).inDays.abs();
    final high = 10 + seed % 9;
    final rain = (seed * 37) % 100;
    final condition = rain >= 60
        ? WeatherCondition.rain
        : rain >= 35
            ? WeatherCondition.cloudy
            : seed.isEven
                ? WeatherCondition.partlyCloudy
                : WeatherCondition.sunny;
    return WeatherEntity(
      city: city,
      date: day,
      temperature: high - 3,
      high: high,
      low: high - 7,
      evening: high - 4,
      condition: condition,
      rainChance: rain >= 60 ? rain - 20 : rain ~/ 2,
      windKmh: 8 + seed % 14,
    );
  }
}
