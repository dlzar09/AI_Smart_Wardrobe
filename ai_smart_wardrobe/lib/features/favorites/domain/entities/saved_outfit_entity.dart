import 'package:equatable/equatable.dart';

import '../../../outfits/domain/entities/outfit_entity.dart';

/// An outfit the user saved to Favorites.
class SavedOutfitEntity extends Equatable {
  const SavedOutfitEntity({
    required this.outfit,
    required this.savedAt,
    this.timesWorn = 0,
  });

  final OutfitEntity outfit;
  final DateTime savedAt;
  final int timesWorn;

  @override
  List<Object?> get props => [outfit, savedAt, timesWorn];
}

enum HistoryStatus {
  /// Today's suggestion, not decided yet.
  suggested('Suggested'),
  worn('Worn'),

  /// A past suggestion that wasn't worn.
  skipped('Skipped');

  const HistoryStatus(this.label);

  final String label;
}

/// One day in "Outfit history".
class HistoryEntryEntity extends Equatable {
  const HistoryEntryEntity({
    required this.id,
    required this.date,
    required this.outfit,
    required this.context,
    required this.status,
  });

  final String id;
  final DateTime date;
  final OutfitEntity outfit;

  /// "Studio visit · 14°"
  final String context;
  final HistoryStatus status;

  @override
  List<Object?> get props => [id, date, outfit, context, status];
}
