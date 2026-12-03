import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/clothing_item_entity.dart';
import '../entities/detected_attributes_entity.dart';

abstract class WardrobeRepository {
  Future<Either<Failure, List<ClothingItemEntity>>> getItems();

  /// Current items, then the full list again after every change, so Home and
  /// Wardrobe stay in sync.
  Stream<List<ClothingItemEntity>> watchItems();

  Future<Either<Failure, ClothingItemEntity>> getItem(String id);

  Future<Either<Failure, ClothingItemEntity>> saveItem(ClothingItemEntity item);

  Future<Either<Failure, Unit>> deleteItem(String id);

  /// Fills an empty wardrobe with example pieces ("Explore a sample wardrobe").
  Future<Either<Failure, List<ClothingItemEntity>>> loadSampleWardrobe();

  /// Stores a captured / picked photo and returns its [imagePath].
  Future<Either<Failure, String>> storeImage(Uint8List bytes);

  Future<Either<Failure, DetectedAttributesEntity>> analyzeImage(
    String imagePath,
  );
}
