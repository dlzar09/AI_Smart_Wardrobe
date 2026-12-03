import '../../domain/entities/weather_entity.dart';

/// Source of today's forecast.
abstract class WeatherDataSource {
  Future<WeatherEntity> getToday({String? city});
}

/// Fixed forecast until a weather API is connected (the design's sample day:
/// 14° rising to 16°, partly cloudy, 10% chance of drizzle).
class SampleWeatherDataSource implements WeatherDataSource {
  @override
  Future<WeatherEntity> getToday({String? city}) async => WeatherEntity(
        city: (city == null || city.isEmpty) ? 'Paris' : city,
        temperature: 14,
        high: 16,
        condition: WeatherCondition.partlyCloudy,
        rainChance: 10,
      );
}
