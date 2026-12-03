import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/clothing_item_entity.dart';
import '../repositories/wardrobe_repository.dart';

class LoadSampleWardrobeUseCase
    extends UseCase<List<ClothingItemEntity>, NoParams> {
  const LoadSampleWardrobeUseCase(this._repository);

  final WardrobeRepository _repository;

  @override
  Future<Either<Failure, List<ClothingItemEntity>>> call(NoParams params) =>
      _repository.loadSampleWardrobe();
}
