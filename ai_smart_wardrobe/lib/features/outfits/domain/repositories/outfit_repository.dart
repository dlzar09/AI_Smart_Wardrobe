import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../entities/occasion.dart';
import '../entities/outfit_entity.dart';
import '../entities/outfit_request.dart';

abstract class OutfitRepository {
  /// Gathers the wardrobe, the forecast for [date] and style preferences.
  Future<Either<Failure, OutfitRequest>> prepare({
    required Occasion occasion,
    DateTime? date,
    bool evening = false,
    String? context,
    DressCode dressCode = DressCode.notSure,
  });

  /// Fails with `IncompleteOutfitFailure` when no complete look exists.
  Either<Failure, OutfitEntity> build(OutfitRequest request);

  List<OutfitEntity> alternatives(OutfitRequest request, {int count = 3});

  List<ScoredItem> replacements(
    OutfitEntity outfit,
    ClothingItemEntity piece,
    OutfitRequest request,
  );

  List<ScoredItem> additions(
    OutfitEntity outfit,
    OutfitRequest request, {
    ClothingCategory? category,
  });

  OutfitEntity rescore(
    OutfitEntity outfit,
    List<ClothingItemEntity> items,
    OutfitRequest request,
  );
}
