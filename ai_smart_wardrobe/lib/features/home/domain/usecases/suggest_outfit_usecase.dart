import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../entities/outfit_entity.dart';
import '../entities/weather_entity.dart';
import '../repositories/home_repository.dart';

class SuggestOutfitUseCase extends UseCase<OutfitEntity, SuggestOutfitParams> {
  const SuggestOutfitUseCase(this._repository);

  final HomeRepository _repository;

  @override
  Future<Either<Failure, OutfitEntity>> call(SuggestOutfitParams params) =>
      _repository.suggestOutfit(
        wardrobe: params.wardrobe,
        weather: params.weather,
        attempt: params.attempt,
      );
}

class SuggestOutfitParams extends Equatable {
  const SuggestOutfitParams({
    required this.wardrobe,
    required this.weather,
    this.attempt = 0,
  });

  final List<ClothingItemEntity> wardrobe;
  final WeatherEntity weather;
  final int attempt;

  @override
  List<Object?> get props => [wardrobe, weather, attempt];
}
