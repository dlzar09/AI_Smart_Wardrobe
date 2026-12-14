import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/favorites_repository.dart';

/// Removes an outfit (by id) from Favorites.
class RemoveSavedOutfitUseCase extends UseCase<Unit, String> {
  const RemoveSavedOutfitUseCase(this._repository);

  final FavoritesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String params) => _repository.remove(params);
}
