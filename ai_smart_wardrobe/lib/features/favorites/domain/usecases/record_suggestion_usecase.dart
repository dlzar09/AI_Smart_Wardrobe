import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import '../repositories/favorites_repository.dart';

/// Logs today's suggested outfit in the history.
class RecordSuggestionUseCase extends UseCase<Unit, OutfitLogParams> {
  const RecordSuggestionUseCase(this._repository);

  final FavoritesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(OutfitLogParams params) =>
      _repository.recordSuggestion(params.outfit, context: params.context);
}

/// An outfit plus the line shown under it in history ("Studio visit · 14°").
class OutfitLogParams extends Equatable {
  const OutfitLogParams({required this.outfit, required this.context});

  final OutfitEntity outfit;
  final String context;

  @override
  List<Object?> get props => [outfit, context];
}
