import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import '../entities/saved_outfit_entity.dart';

abstract class FavoritesRepository {
  /// Saved outfits, newest first; re-emits on every change.
  Stream<List<SavedOutfitEntity>> watchSaved();

  Future<Either<Failure, Unit>> save(OutfitEntity outfit);

  Future<Either<Failure, Unit>> remove(String outfitId);

  /// History, newest first; re-emits on every change.
  Stream<List<HistoryEntryEntity>> watchHistory();

  /// Logs today's suggestion once per day (kept unless it is worn).
  Future<Either<Failure, Unit>> recordSuggestion(
    OutfitEntity outfit, {
    required String context,
  });

  /// "Wear today": logs it as worn and updates each piece's wear count.
  Future<Either<Failure, Unit>> markWorn(
    OutfitEntity outfit, {
    required String context,
  });
}
