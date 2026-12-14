import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import '../entities/event_entity.dart';

abstract class PlannerRepository {
  /// All events by start time; re-emits on every change.
  Stream<List<EventEntity>> watchEvents();

  /// Adds or replaces an event.
  Future<Either<Failure, EventEntity>> saveEvent(EventEntity event);

  Future<Either<Failure, Unit>> deleteEvent(String id);

  /// Attaches [outfit] to the event, or clears it when `null` (Undo).
  Future<Either<Failure, Unit>> planOutfit(String eventId, OutfitEntity? outfit);
}
