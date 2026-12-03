import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/clothing_item_entity.dart';
import '../repositories/wardrobe_repository.dart';

class GetClothingItemUseCase extends UseCase<ClothingItemEntity, String> {
  const GetClothingItemUseCase(this._repository);

  final WardrobeRepository _repository;

  @override
  Future<Either<Failure, ClothingItemEntity>> call(String params) =>
      _repository.getItem(params);
}
