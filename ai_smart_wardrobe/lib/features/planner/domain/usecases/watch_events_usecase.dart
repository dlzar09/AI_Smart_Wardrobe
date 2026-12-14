import '../entities/event_entity.dart';
import '../repositories/planner_repository.dart';

/// Planner events stream (calendar, Home "Upcoming occasions").
class WatchEventsUseCase {
  const WatchEventsUseCase(this._repository);

  final PlannerRepository _repository;

  Stream<List<EventEntity>> call() => _repository.watchEvents();
}
