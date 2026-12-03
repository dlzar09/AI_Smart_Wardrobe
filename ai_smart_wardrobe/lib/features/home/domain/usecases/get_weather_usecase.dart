import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/weather_entity.dart';
import '../repositories/home_repository.dart';

/// Today's weather for [params] (the city from setup), or the device's city.
class GetWeatherUseCase extends UseCase<WeatherEntity, String?> {
  const GetWeatherUseCase(this._repository);

  final HomeRepository _repository;

  @override
  Future<Either<Failure, WeatherEntity>> call(String? params) =>
      _repository.getWeather(city: params);
}
