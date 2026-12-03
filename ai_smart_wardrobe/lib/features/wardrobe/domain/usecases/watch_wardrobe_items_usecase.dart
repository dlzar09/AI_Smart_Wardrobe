import '../entities/clothing_item_entity.dart';
import '../repositories/wardrobe_repository.dart';

/// Streams the wardrobe: the current items first, then every update.
class WatchWardrobeItemsUseCase {
  const WatchWardrobeItemsUseCase(this._repository);

  final WardrobeRepository _repository;

  Stream<List<ClothingItemEntity>> call() => _repository.watchItems();
}
