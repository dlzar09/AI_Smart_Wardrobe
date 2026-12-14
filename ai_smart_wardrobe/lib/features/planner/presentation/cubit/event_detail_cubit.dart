import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../outfits/domain/entities/outfit_entity.dart';
import '../../../outfits/domain/entities/outfit_request.dart';
import '../../../outfits/domain/usecases/build_outfit_usecase.dart';
import '../../../outfits/domain/usecases/get_alternatives_usecase.dart';
import '../../../outfits/domain/usecases/prepare_outfit_request_usecase.dart';
import '../../../outfits/domain/usecases/rank_additions_usecase.dart';
import '../../../outfits/domain/usecases/rank_replacements_usecase.dart';
import '../../../outfits/domain/usecases/rescore_outfit_usecase.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../domain/entities/event_entity.dart';
import '../../domain/usecases/delete_event_usecase.dart';
import '../../domain/usecases/plan_outfit_usecase.dart';
import '../../domain/usecases/watch_events_usecase.dart';

enum EventDetailStatus { loading, ready, noOutfit, planned, deleted, missing }

class EventDetailState extends Equatable {
  const EventDetailState({
    this.status = EventDetailStatus.loading,
    this.event,
    this.request,
    this.outfit,
    this.alternatives = const [],
    this.message,
  });

  final EventDetailStatus status;
  final EventEntity? event;
  final OutfitRequest? request;

  /// The planned outfit, or the stylist's recommendation.
  final OutfitEntity? outfit;
  final List<OutfitEntity> alternatives;

  /// Explains [EventDetailStatus.noOutfit].
  final String? message;

  EventDetailState copyWith({
    EventDetailStatus? status,
    EventEntity? event,
    OutfitRequest? request,
    OutfitEntity? outfit,
    List<OutfitEntity>? alternatives,
    String? Function()? message,
  }) =>
      EventDetailState(
        status: status ?? this.status,
        event: event ?? this.event,
        request: request ?? this.request,
        outfit: outfit ?? this.outfit,
        alternatives: alternatives ?? this.alternatives,
        message: message != null ? message() : this.message,
      );

  @override
  List<Object?> get props => [status, event, request, outfit, alternatives, message];
}

/// 07 · 04 Planner — Event & Recommended Outfit.
class EventDetailCubit extends Cubit<EventDetailState> {
  EventDetailCubit({
    required this.eventId,
    required WatchEventsUseCase watchEvents,
    required PrepareOutfitRequestUseCase prepareRequest,
    required BuildOutfitUseCase buildOutfit,
    required GetAlternativesUseCase getAlternatives,
    required RankReplacementsUseCase rankReplacements,
    required RankAdditionsUseCase rankAdditions,
    required RescoreOutfitUseCase rescore,
    required PlanOutfitUseCase planOutfit,
    required DeleteEventUseCase deleteEvent,
  })  : _watch = watchEvents,
        _prepare = prepareRequest,
        _build = buildOutfit,
        _alternatives = getAlternatives,
        _replacements = rankReplacements,
        _additions = rankAdditions,
        _rescore = rescore,
        _plan = planOutfit,
        _delete = deleteEvent,
        super(const EventDetailState());

  final String eventId;
  final WatchEventsUseCase _watch;
  final PrepareOutfitRequestUseCase _prepare;
  final BuildOutfitUseCase _build;
  final GetAlternativesUseCase _alternatives;
  final RankReplacementsUseCase _replacements;
  final RankAdditionsUseCase _additions;
  final RescoreOutfitUseCase _rescore;
  final PlanOutfitUseCase _plan;
  final DeleteEventUseCase _delete;

  StreamSubscription<List<EventEntity>>? _sub;

  void load() {
    _sub?.cancel();
    _sub = _watch().listen((events) async {
      final event = events.where((e) => e.id == eventId).firstOrNull;
      if (event == null) {
        if (state.status != EventDetailStatus.deleted) {
          emit(state.copyWith(status: EventDetailStatus.missing));
        }
        return;
      }
      final first = state.event == null;
      emit(state.copyWith(event: event));
      if (first) await _recommend(event);
    });
  }

  Future<void> _recommend(EventEntity event) async {
    final prepared = await _prepare(
      PrepareOutfitParams(
        occasion: event.occasion,
        date: event.start,
        evening: event.isEvening,
        context: event.outfitContext,
        dressCode: event.dressCode,
      ),
    );
    if (isClosed) return;
    await prepared.fold(
      (failure) async => emit(
        state.copyWith(
          status: EventDetailStatus.noOutfit,
          message: () => failure.message,
        ),
      ),
      (request) async {
        emit(state.copyWith(request: request));
        if (event.outfit != null) {
          emit(state.copyWith(status: EventDetailStatus.ready, outfit: event.outfit));
          return;
        }
        final built = await _build(request);
        if (isClosed) return;
        built.fold(
          (failure) => emit(
            state.copyWith(
              status: EventDetailStatus.noOutfit,
              message: () => failure.message,
            ),
          ),
          (outfit) => emit(
            state.copyWith(status: EventDetailStatus.ready, outfit: outfit),
          ),
        );
      },
    );
  }

  /// "3 options": the recommendation plus alternatives.
  void loadAlternatives() {
    final request = state.request;
    if (request == null) return;
    emit(state.copyWith(alternatives: _alternatives(request)));
  }

  void choose(OutfitEntity outfit) => emit(state.copyWith(outfit: outfit));

  List<ScoredItem> replacementsFor(ClothingItemEntity piece) =>
      state.outfit == null || state.request == null
          ? const []
          : _replacements(state.outfit!, piece, state.request!);

  List<ScoredItem> additions() => state.outfit == null || state.request == null
      ? const []
      : _additions(state.outfit!, state.request!);

  void swap(ClothingItemEntity piece, ClothingItemEntity replacement) {
    final o = state.outfit;
    final r = state.request;
    if (o == null || r == null) return;
    emit(
      state.copyWith(
        outfit: _rescore(o, [for (final i in o.items) i.id == piece.id ? replacement : i], r),
      ),
    );
  }

  void addPiece(ClothingItemEntity piece) {
    final o = state.outfit;
    final r = state.request;
    if (o == null || r == null) return;
    emit(state.copyWith(outfit: _rescore(o, [...o.items, piece], r)));
  }

  /// "Select outfit".
  Future<void> selectOutfit() async {
    final outfit = state.outfit;
    if (outfit == null) return;
    final result = await _plan(PlanOutfitParams(eventId: eventId, outfit: outfit));
    result.fold(
      (failure) => emit(state.copyWith(message: () => failure.message)),
      (_) => emit(state.copyWith(status: EventDetailStatus.planned)),
    );
  }

  Future<void> delete() async {
    emit(state.copyWith(status: EventDetailStatus.deleted));
    await _delete(eventId);
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
