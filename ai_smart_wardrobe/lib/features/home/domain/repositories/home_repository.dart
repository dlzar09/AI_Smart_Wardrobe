import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../entities/outfit_entity.dart';
import '../entities/weather_entity.dart';

abstract class HomeRepository {
  Future<Either<Failure, WeatherEntity>> getWeather({String? city});

  /// [attempt] 0 is today's pick; each "Try another" asks for the next one.
  Future<Either<Failure, OutfitEntity>> suggestOutfit({
    required List<ClothingItemEntity> wardrobe,
    required WeatherEntity weather,
    required int attempt,
  });
}
