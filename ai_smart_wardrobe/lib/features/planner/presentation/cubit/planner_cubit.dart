import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/event_entity.dart';
import '../../domain/usecases/plan_outfit_usecase.dart';
import '../../domain/usecases/watch_events_usecase.dart';

enum CalendarView { month, week, day }

class PlannerState extends Equatable {
  PlannerState({
    DateTime? month,
    DateTime? selected,
    this.view = CalendarView.month,
    this.events = const [],
    this.loaded = false,
  })  : month = month ?? _firstOfMonth(DateTime.now()),
        selected = selected ?? _day(DateTime.now());

  /// First day of the visible month.
  final DateTime month;
  final DateTime selected;
  final CalendarView view;
  final List<EventEntity> events;
  final bool loaded;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
  static DateTime _firstOfMonth(DateTime d) => DateTime(d.year, d.month);

  List<EventEntity> eventsOn(DateTime day) =>
      events.where((e) => _day(e.start) == _day(day)).toList();

  bool hasEvents(DateTime day) => events.any((e) => _day(e.start) == _day(day));

  /// Events after the selected day ("Coming up").
  List<EventEntity> get comingUp => events
      .where((e) => _day(e.start).isAfter(selected))
      .take(5)
      .toList();

  /// Monday of the selected week.
  DateTime get weekStart =>
      selected.subtract(Duration(days: selected.weekday - DateTime.monday));

  PlannerState copyWith({
    DateTime? month,
    DateTime? selected,
    CalendarView? view,
    List<EventEntity>? events,
    bool? loaded,
  }) =>
      PlannerState(
        month: month ?? this.month,
        selected: selected ?? this.selected,
        view: view ?? this.view,
        events: events ?? this.events,
        loaded: loaded ?? this.loaded,
      );

  @override
  List<Object?> get props => [month, selected, view, events, loaded];
}

/// 07 · Planner — Calendar (and Saved Planned Outfits).
class PlannerCubit extends Cubit<PlannerState> {
  PlannerCubit({
    required WatchEventsUseCase watchEvents,
    required PlanOutfitUseCase planOutfit,
  })  : _watchEvents = watchEvents,
        _planOutfit = planOutfit,
        super(PlannerState());

  final WatchEventsUseCase _watchEvents;
  final PlanOutfitUseCase _planOutfit;

  /// "Undo" on the planned toast.
  Future<void> unplan(String eventId) =>
      _planOutfit(PlanOutfitParams(eventId: eventId));
  StreamSubscription<List<EventEntity>>? _sub;

  void load() {
    _sub?.cancel();
    _sub = _watchEvents().listen(
      (events) => emit(state.copyWith(events: events, loaded: true)),
    );
  }

  void select(DateTime day) => emit(
        state.copyWith(
          selected: DateTime(day.year, day.month, day.day),
          month: DateTime(day.year, day.month),
        ),
      );

  void changeMonth(int delta) {
    final m = DateTime(state.month.year, state.month.month + delta);
    emit(state.copyWith(month: m, selected: m));
  }

  void shiftWeek(int delta) =>
      select(state.selected.add(Duration(days: 7 * delta)));

  void setView(CalendarView view) => emit(state.copyWith(view: view));

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
