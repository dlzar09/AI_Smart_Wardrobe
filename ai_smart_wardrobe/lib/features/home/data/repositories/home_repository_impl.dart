import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../domain/entities/outfit_entity.dart';
import '../../domain/entities/weather_entity.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/outfit_engine_datasource.dart';
import '../datasources/weather_datasource.dart';

class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl({
    required WeatherDataSource weather,
    required OutfitEngineDataSource outfitEngine,
  })  : _weather = weather,
        _engine = outfitEngine;

  final WeatherDataSource _weather;
  final OutfitEngineDataSource _engine;

  @override
  Future<Either<Failure, WeatherEntity>> getWeather({String? city}) async {
    try {
      return Right(await _weather.getToday(city: city));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, OutfitEntity>> suggestOutfit({
    required List<ClothingItemEntity> wardrobe,
    required WeatherEntity weather,
    required int attempt,
  }) async {
    try {
      return Right(
        _engine.suggest(wardrobe: wardrobe, weather: weather, attempt: attempt),
      );
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
