import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/combine_streams.dart';
import '../../../outfits/data/models/outfit_model.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import '../../../wardrobe/domain/repositories/wardrobe_repository.dart';
import '../../domain/entities/event_entity.dart';
import '../../domain/repositories/planner_repository.dart';
import '../datasources/planner_local_datasource.dart';
import '../models/event_model.dart';

class PlannerRepositoryImpl implements PlannerRepository {
  PlannerRepositoryImpl({
    required PlannerLocalDataSource local,
    required WardrobeRepository wardrobe,
  })  : _local = local,
        _wardrobe = wardrobe;

  final PlannerLocalDataSource _local;
  final WardrobeRepository _wardrobe;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<List<EventEntity>> watchEvents() => combineWithChanges(
        _wardrobe.watchItems(),
        _changes.stream,
        (items) {
          final byId = {for (final i in items) i.id: i};
          List<Map<String, dynamic>> records;
          try {
            records = _local.read();
          } on CacheException {
            records = const [];
          }
          return [for (final r in records) EventModel.fromJson(r, byId)]
            ..sort((a, b) => a.start.compareTo(b.start));
        },
      );

  @override
  Future<Either<Failure, EventEntity>> saveEvent(EventEntity event) async {
    final result = await _guard(() async {
      final records = _local.read()..removeWhere((r) => r['id'] == event.id);
      records.add(EventModel.toJson(event));
      await _local.write(records);
    });
    return result.map((_) => event);
  }

  @override
  Future<Either<Failure, Unit>> deleteEvent(String id) => _guard(() async {
        final records = _local.read()..removeWhere((r) => r['id'] == id);
        await _local.write(records);
      });

  @override
  Future<Either<Failure, Unit>> planOutfit(
    String eventId,
    OutfitEntity? outfit,
  ) =>
      _guard(() async {
        final records = _local.read();
        for (final r in records) {
          if (r['id'] != eventId) continue;
          r['outfit'] = outfit == null ? null : OutfitModel.toJson(outfit);
          r['planned_at'] =
              outfit == null ? null : DateTime.now().toIso8601String();
        }
        await _local.write(records);
      });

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
