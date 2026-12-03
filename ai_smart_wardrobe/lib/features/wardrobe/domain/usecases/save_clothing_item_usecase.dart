import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/clothing_item_entity.dart';
import '../repositories/wardrobe_repository.dart';

/// Adds a new item or replaces an existing one with the same id.
class SaveClothingItemUseCase
    extends UseCase<ClothingItemEntity, ClothingItemEntity> {
  const SaveClothingItemUseCase(this._repository);

  final WardrobeRepository _repository;

  @override
  Future<Either<Failure, ClothingItemEntity>> call(ClothingItemEntity params) =>
      _repository.saveItem(params);
}
