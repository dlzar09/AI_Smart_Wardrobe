import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/outfit_entity.dart';
import '../entities/outfit_request.dart';
import '../repositories/outfit_repository.dart';

/// Builds the best outfit for a request (Style me, Regenerate, Try another).
class BuildOutfitUseCase extends UseCase<OutfitEntity, OutfitRequest> {
  const BuildOutfitUseCase(this._repository);

  final OutfitRepository _repository;

  @override
  Future<Either<Failure, OutfitEntity>> call(OutfitRequest params) async =>
      _repository.build(params);
}
