import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/planner_repository.dart';

class DeleteEventUseCase extends UseCase<Unit, String> {
  const DeleteEventUseCase(this._repository);

  final PlannerRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String params) =>
      _repository.deleteEvent(params);
}
