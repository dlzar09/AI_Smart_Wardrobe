import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import '../repositories/favorites_repository.dart';

/// Adds an outfit to Favorites.
class SaveOutfitUseCase extends UseCase<Unit, OutfitEntity> {
  const SaveOutfitUseCase(this._repository);

  final FavoritesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(OutfitEntity params) => _repository.save(params);
}
