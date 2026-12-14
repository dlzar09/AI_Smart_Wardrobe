import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/combine_streams.dart';
import '../../../outfits/data/models/outfit_model.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../../wardrobe/domain/repositories/wardrobe_repository.dart';
import '../../domain/entities/saved_outfit_entity.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasources/favorites_local_datasource.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl({
    required FavoritesLocalDataSource local,
    required WardrobeRepository wardrobe,
  })  : _local = local,
        _wardrobe = wardrobe;

  final FavoritesLocalDataSource _local;
  final WardrobeRepository _wardrobe;
  final _changes = StreamController<void>.broadcast();

  Map<String, ClothingItemEntity> _byId(List<ClothingItemEntity> items) =>
      {for (final i in items) i.id: i};

  @override
  Stream<List<SavedOutfitEntity>> watchSaved() => combineWithChanges(
        _wardrobe.watchItems(),
        _changes.stream,
        (items) {
          final byId = _byId(items);
          final saved = <SavedOutfitEntity>[];
          for (final r in _safeRead(_local.readSaved)) {
            final outfit = OutfitModel.fromJson(
              r['outfit'] as Map<String, dynamic>,
              byId,
            );
            if (outfit == null) continue;
            saved.add(
              SavedOutfitEntity(
                outfit: outfit,
                savedAt: DateTime.parse(r['saved_at'] as String),
                timesWorn: r['times_worn'] as int? ?? 0,
              ),
            );
          }
          return saved..sort((a, b) => b.savedAt.compareTo(a.savedAt));
        },
      );

  @override
  Stream<List<HistoryEntryEntity>> watchHistory() => combineWithChanges(
        _wardrobe.watchItems(),
        _changes.stream,
        (items) {
          final byId = _byId(items);
          final today = _day(DateTime.now());
          final entries = <HistoryEntryEntity>[];
          for (final r in _safeRead(_local.readHistory)) {
            final outfit = OutfitModel.fromJson(
              r['outfit'] as Map<String, dynamic>,
              byId,
            );
            if (outfit == null) continue;
            final date = DateTime.parse(r['date'] as String);
            var status = HistoryStatus.values.byName(r['status'] as String);
            if (status == HistoryStatus.suggested && _day(date).isBefore(today)) {
              status = HistoryStatus.skipped;
            }
            entries.add(
              HistoryEntryEntity(
                id: r['id'] as String,
                date: date,
                outfit: outfit,
                context: r['context'] as String? ?? '',
                status: status,
              ),
            );
          }
          return entries..sort((a, b) => b.date.compareTo(a.date));
        },
      );

  @override
  Future<Either<Failure, Unit>> save(OutfitEntity outfit) => _guard(() async {
        final records = _local.readSaved()
          ..removeWhere((r) => (r['outfit'] as Map)['id'] == outfit.id)
          ..add({
            'outfit': OutfitModel.toJson(outfit),
            'saved_at': DateTime.now().toIso8601String(),
            'times_worn': 0,
          });
        await _local.writeSaved(records);
      });

  @override
  Future<Either<Failure, Unit>> remove(String outfitId) => _guard(() async {
        final records = _local.readSaved()
          ..removeWhere((r) => (r['outfit'] as Map)['id'] == outfitId);
        await _local.writeSaved(records);
      });

  @override
  Future<Either<Failure, Unit>> recordSuggestion(
    OutfitEntity outfit, {
    required String context,
  }) =>
      _guard(() async {
        final records = _local.readHistory();
        final today = _day(DateTime.now());
        final existing = records.indexWhere(
          (r) => _day(DateTime.parse(r['date'] as String)) == today,
        );
        if (existing != -1) {
          // Keep a worn entry; otherwise follow the latest suggestion.
          if (records[existing]['status'] == HistoryStatus.worn.name) return;
          records.removeAt(existing);
        }
        records.add(_entry(outfit, context, HistoryStatus.suggested));
        await _local.writeHistory(records);
      });

  @override
  Future<Either<Failure, Unit>> markWorn(
    OutfitEntity outfit, {
    required String context,
  }) =>
      _guard(() async {
        final today = _day(DateTime.now());
        final history = _local.readHistory()
          ..removeWhere(
            (r) => _day(DateTime.parse(r['date'] as String)) == today,
          )
          ..add(_entry(outfit, context, HistoryStatus.worn));
        await _local.writeHistory(history);

        final saved = _local.readSaved();
        for (final r in saved) {
          if ((r['outfit'] as Map)['id'] == outfit.id) {
            r['times_worn'] = (r['times_worn'] as int? ?? 0) + 1;
          }
        }
        await _local.writeSaved(saved);

        final now = DateTime.now();
        for (final piece in outfit.items) {
          await _wardrobe.saveItem(
            piece.copyWith(timesWorn: piece.timesWorn + 1, lastWorn: () => now),
          );
        }
      });

  Map<String, dynamic> _entry(
    OutfitEntity outfit,
    String context,
    HistoryStatus status,
  ) =>
      {
        'id': 'history-${DateTime.now().microsecondsSinceEpoch}',
        'date': DateTime.now().toIso8601String(),
        'outfit': OutfitModel.toJson(outfit),
        'context': context,
        'status': status.name,
      };

  DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  List<Map<String, dynamic>> _safeRead(
    List<Map<String, dynamic>> Function() read,
  ) {
    try {
      return read();
    } on CacheException {
      return const [];
    }
  }

  Future<Either<Failure, Unit>> _guard(Future<void> Function() action) async {
    try {
      await action();
      _changes.add(null);
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
