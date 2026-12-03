import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/detected_attributes_entity.dart';
import '../repositories/wardrobe_repository.dart';

class AnalyzeClothingImageUseCase
    extends UseCase<DetectedAttributesEntity, String> {
  const AnalyzeClothingImageUseCase(this._repository);

  final WardrobeRepository _repository;

  @override
  Future<Either<Failure, DetectedAttributesEntity>> call(String params) =>
      _repository.analyzeImage(params);
}
