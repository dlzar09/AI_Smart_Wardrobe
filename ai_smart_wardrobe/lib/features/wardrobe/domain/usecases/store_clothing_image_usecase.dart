import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/wardrobe_repository.dart';

/// Saves photo bytes and returns the image path to store on the item.
class StoreClothingImageUseCase extends UseCase<String, Uint8List> {
  const StoreClothingImageUseCase(this._repository);

  final WardrobeRepository _repository;

  @override
  Future<Either<Failure, String>> call(Uint8List params) =>
      _repository.storeImage(params);
}
