import '../entities/saved_outfit_entity.dart';
import '../repositories/favorites_repository.dart';

/// Saved outfits stream (Favorites).
class WatchSavedOutfitsUseCase {
  const WatchSavedOutfitsUseCase(this._repository);

  final FavoritesRepository _repository;

  Stream<List<SavedOutfitEntity>> call() => _repository.watchSaved();
}
