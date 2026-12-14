import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/weather_entity.dart';
import '../repositories/weather_repository.dart';

/// Forecast for a day (today when [params] is `null`).
class GetWeatherUseCase extends UseCase<WeatherEntity, DateTime?> {
  const GetWeatherUseCase(this._repository);

  final WeatherRepository _repository;

  @override
  Future<Either<Failure, WeatherEntity>> call(DateTime? params) =>
      _repository.forecast(params ?? DateTime.now());
}
