import '../entities/saved_outfit_entity.dart';
import '../repositories/favorites_repository.dart';

/// Outfit history stream.
class WatchOutfitHistoryUseCase {
  const WatchOutfitHistoryUseCase(this._repository);

  final FavoritesRepository _repository;

  Stream<List<HistoryEntryEntity>> call() => _repository.watchHistory();
}
