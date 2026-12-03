import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/wardrobe_repository.dart';

class DeleteClothingItemUseCase extends UseCase<Unit, String> {
  const DeleteClothingItemUseCase(this._repository);

  final WardrobeRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String params) =>
      _repository.deleteItem(params);
}
