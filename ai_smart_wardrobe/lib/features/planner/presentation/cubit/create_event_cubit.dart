import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../outfits/domain/entities/occasion.dart';
import '../../domain/entities/event_entity.dart';
import '../../domain/usecases/save_event_usecase.dart';

enum CreateEventStatus { editing, saving, saved }

class CreateEventState extends Equatable {
  const CreateEventState({
    required this.date,
    this.name = '',
    this.occasion,
    this.start = const TimeOfDay(hour: 19, minute: 30),
    this.end,
    this.location = '',
    this.dressCode = DressCode.notSure,
    this.styleWithAi = true,
    this.remind = true,
    this.status = CreateEventStatus.editing,
    this.savedId,
    this.message,
  });

  final DateTime date;
  final String name;
  final Occasion? occasion;
  final TimeOfDay start;
  final TimeOfDay? end;
  final String location;
  final DressCode dressCode;

  /// "Style it with AI": open the event with a recommended outfit.
  final bool styleWithAi;

  /// "Remind me the night before".
  final bool remind;
  final CreateEventStatus status;
  final String? savedId;
  final String? message;

  bool get canSave =>
      name.trim().isNotEmpty && occasion != null && status == CreateEventStatus.editing;

  CreateEventState copyWith({
    DateTime? date,
    String? name,
    Occasion? occasion,
    TimeOfDay? start,
    TimeOfDay? Function()? end,
    String? location,
    DressCode? dressCode,
    bool? styleWithAi,
    bool? remind,
    CreateEventStatus? status,
    String? savedId,
    String? Function()? message,
  }) =>
      CreateEventState(
        date: date ?? this.date,
        name: name ?? this.name,
        occasion: occasion ?? this.occasion,
        start: start ?? this.start,
        end: end != null ? end() : this.end,
        location: location ?? this.location,
        dressCode: dressCode ?? this.dressCode,
        styleWithAi: styleWithAi ?? this.styleWithAi,
        remind: remind ?? this.remind,
        status: status ?? this.status,
        savedId: savedId ?? this.savedId,
        message: message != null ? message() : this.message,
      );

  @override
  List<Object?> get props => [
        date,
        name,
        occasion,
        start,
        end,
        location,
        dressCode,
        styleWithAi,
        remind,
        status,
        savedId,
        message,
      ];
}

/// 07 · 02 Planner — Create Event (and 03 Choose Occasion sheet).
class CreateEventCubit extends Cubit<CreateEventState> {
  CreateEventCubit({required SaveEventUseCase saveEvent, DateTime? date})
      : _saveEvent = saveEvent,
        super(CreateEventState(date: date ?? DateTime.now()));

  final SaveEventUseCase _saveEvent;

  void nameChanged(String v) => emit(state.copyWith(name: v));

  void occasionChanged(Occasion v) => emit(state.copyWith(occasion: v));

  void dateChanged(DateTime v) => emit(state.copyWith(date: v));

  void timesChanged(TimeOfDay start, TimeOfDay? end) =>
      emit(state.copyWith(start: start, end: () => end));

  void locationChanged(String v) => emit(state.copyWith(location: v));

  void dressCodeChanged(DressCode v) => emit(state.copyWith(dressCode: v));

  void styleWithAiChanged(bool v) => emit(state.copyWith(styleWithAi: v));

  void remindChanged(bool v) => emit(state.copyWith(remind: v));

  Future<void> save() async {
    if (!state.canSave) return;
    emit(state.copyWith(status: CreateEventStatus.saving));
    DateTime at(TimeOfDay t) =>
        DateTime(state.date.year, state.date.month, state.date.day, t.hour, t.minute);
    final start = at(state.start);
    var end = state.end == null ? null : at(state.end!);
    if (end != null && !end.isAfter(start)) end = end.add(const Duration(days: 1));
    final event = EventEntity(
      id: 'event-${DateTime.now().microsecondsSinceEpoch}',
      name: state.name.trim(),
      occasion: state.occasion!,
      start: start,
      end: end,
      location: state.location.trim().isEmpty ? null : state.location.trim(),
      dressCode: state.dressCode,
      remind: state.remind,
    );
    final result = await _saveEvent(event);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CreateEventStatus.editing,
          message: () => failure.message,
        ),
      ),
      (saved) => emit(
        state.copyWith(status: CreateEventStatus.saved, savedId: saved.id),
      ),
    );
  }
}
