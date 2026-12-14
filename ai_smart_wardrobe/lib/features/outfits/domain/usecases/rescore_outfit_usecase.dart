import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../entities/outfit_entity.dart';
import '../entities/outfit_request.dart';
import '../repositories/outfit_repository.dart';

/// Recomputes score and reasoning after a swap or addition.
class RescoreOutfitUseCase {
  const RescoreOutfitUseCase(this._repository);

  final OutfitRepository _repository;

  OutfitEntity call(
    OutfitEntity outfit,
    List<ClothingItemEntity> items,
    OutfitRequest request,
  ) =>
      _repository.rescore(outfit, items, request);
}
