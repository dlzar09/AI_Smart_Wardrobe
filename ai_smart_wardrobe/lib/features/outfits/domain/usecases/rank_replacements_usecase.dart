import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../entities/outfit_entity.dart';
import '../entities/outfit_request.dart';
import '../repositories/outfit_repository.dart';

/// "Replace top": pieces ranked by the match they would give.
class RankReplacementsUseCase {
  const RankReplacementsUseCase(this._repository);

  final OutfitRepository _repository;

  List<ScoredItem> call(
    OutfitEntity outfit,
    ClothingItemEntity piece,
    OutfitRequest request,
  ) =>
      _repository.replacements(outfit, piece, request);
}
