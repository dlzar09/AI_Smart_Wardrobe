import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../setup/data/datasources/setup_local_datasource.dart';
import '../../domain/entities/weather_entity.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/weather_datasource.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  const WeatherRepositoryImpl({
    required WeatherDataSource weather,
    required SetupLocalDataSource preferences,
  })  : _weather = weather,
        _preferences = preferences;

  final WeatherDataSource _weather;
  final SetupLocalDataSource _preferences;

  static const _defaultCity = 'Paris';

  @override
  Future<Either<Failure, WeatherEntity>> forecast(DateTime date) async {
    try {
      final city = _preferences.getPreferences().city;
      return Right(
        await _weather.forecast(
          city: city == null || city.isEmpty ? _defaultCity : city,
          date: date,
        ),
      );
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    }
  }
}
