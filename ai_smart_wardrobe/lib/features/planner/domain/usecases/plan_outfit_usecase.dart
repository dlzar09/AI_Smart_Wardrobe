import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import '../repositories/planner_repository.dart';

/// "Select outfit" on an event (or Undo with a `null` outfit).
class PlanOutfitUseCase extends UseCase<Unit, PlanOutfitParams> {
  const PlanOutfitUseCase(this._repository);

  final PlannerRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(PlanOutfitParams params) =>
      _repository.planOutfit(params.eventId, params.outfit);
}

class PlanOutfitParams extends Equatable {
  const PlanOutfitParams({required this.eventId, this.outfit});

  final String eventId;
  final OutfitEntity? outfit;

  @override
  List<Object?> get props => [eventId, outfit];
}
