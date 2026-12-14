import '../../../../core/error/failures.dart';
import 'outfit_entity.dart';

/// The wardrobe can't make a complete look for the request (e.g. a wedding
/// with no dressy shoes). Drives "We couldn't complete this look".
class IncompleteOutfitFailure extends Failure {
  const IncompleteOutfitFailure(
    super.message, {
    required this.missing,
    this.closest,
    this.unlocks = 0,
  });

  /// What would fix it, e.g. "dressy shoes".
  final String missing;

  /// Best partial look (dress code relaxed), if any.
  final OutfitEntity? closest;

  /// How many more outfits adding [missing] would unlock.
  final int unlocks;

  @override
  List<Object?> get props => [message, missing, closest, unlocks];
}
