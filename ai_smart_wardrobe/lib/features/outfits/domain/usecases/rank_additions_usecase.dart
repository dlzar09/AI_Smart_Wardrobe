import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../entities/outfit_entity.dart';
import '../entities/outfit_request.dart';
import '../repositories/outfit_repository.dart';

/// "Add a piece": pieces ranked by the match they would give.
class RankAdditionsUseCase {
  const RankAdditionsUseCase(this._repository);

  final OutfitRepository _repository;

  List<ScoredItem> call(
    OutfitEntity outfit,
    OutfitRequest request, {
    ClothingCategory? category,
  }) =>
      _repository.additions(outfit, request, category: category);
}
