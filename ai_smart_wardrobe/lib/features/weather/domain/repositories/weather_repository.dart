import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/weather_entity.dart';

abstract class WeatherRepository {
  /// Forecast for [date] in the user's city (from setup or Weather & location).
  Future<Either<Failure, WeatherEntity>> forecast(DateTime date);
}
