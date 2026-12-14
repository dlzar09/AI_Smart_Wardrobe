import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/event_entity.dart';
import '../repositories/planner_repository.dart';

/// Creates or updates a planner event.
class SaveEventUseCase extends UseCase<EventEntity, EventEntity> {
  const SaveEventUseCase(this._repository);

  final PlannerRepository _repository;

  @override
  Future<Either<Failure, EventEntity>> call(EventEntity params) =>
      _repository.saveEvent(params);
}
