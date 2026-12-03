import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/clothing_item_entity.dart';
import '../repositories/wardrobe_repository.dart';

class ToggleFavoriteUseCase
    extends UseCase<ClothingItemEntity, ClothingItemEntity> {
  const ToggleFavoriteUseCase(this._repository);

  final WardrobeRepository _repository;

  @override
  Future<Either<Failure, ClothingItemEntity>> call(ClothingItemEntity params) =>
      _repository.saveItem(params.copyWith(isFavorite: !params.isFavorite));
}
