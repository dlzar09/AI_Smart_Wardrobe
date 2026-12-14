import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/favorites_repository.dart';
import 'record_suggestion_usecase.dart';

/// "Wear today": logs the outfit as worn and updates its pieces.
class MarkOutfitWornUseCase extends UseCase<Unit, OutfitLogParams> {
  const MarkOutfitWornUseCase(this._repository);

  final FavoritesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(OutfitLogParams params) =>
      _repository.markWorn(params.outfit, context: params.context);
}
