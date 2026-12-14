import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/domain/usecases/get_current_user_usecase.dart';
import '../../../favorites/domain/usecases/record_suggestion_usecase.dart';
import '../../../outfits/domain/entities/occasion.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import '../../../outfits/domain/usecases/build_outfit_usecase.dart';
import '../../../outfits/domain/usecases/prepare_outfit_request_usecase.dart';
import '../../../planner/domain/entities/event_entity.dart';
import '../../../planner/domain/usecases/watch_events_usecase.dart';
import '../../../profile/domain/entities/profile_settings_entity.dart';
import '../../../profile/domain/usecases/get_weather_settings_usecase.dart';
import '../../../setup/domain/usecases/get_style_preferences_usecase.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../../wardrobe/domain/usecases/watch_wardrobe_items_usecase.dart';
import '../../../weather/domain/entities/weather_entity.dart';
import '../../../weather/domain/usecases/get_weather_usecase.dart';

part 'home_state.dart';

/// 03 · Home Dashboard. Today's outfit comes from the shared outfit engine:
/// dressed for today's planned event when there is one, otherwise everyday.
/// Rebuilds whenever the wardrobe or the planner changes.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required GetCurrentUserUseCase getCurrentUser,
    required GetStylePreferencesUseCase getStylePreferences,
    required GetWeatherSettingsUseCase getWeatherSettings,
    required WatchWardrobeItemsUseCase watchWardrobe,
    required WatchEventsUseCase watchEvents,
    required GetWeatherUseCase getWeather,
    required PrepareOutfitRequestUseCase prepareOutfit,
    required BuildOutfitUseCase buildOutfit,
    required RecordSuggestionUseCase recordSuggestion,
    this.restyleStepDuration = const Duration(milliseconds: 700),
  })  : _getCurrentUser = getCurrentUser,
        _getStylePreferences = getStylePreferences,
        _getWeatherSettings = getWeatherSettings,
        _watchWardrobe = watchWardrobe,
        _watchEvents = watchEvents,
        _getWeather = getWeather,
        _prepare = prepareOutfit,
        _build = buildOutfit,
        _record = recordSuggestion,
        super(const HomeState());

  final GetCurrentUserUseCase _getCurrentUser;
  final GetStylePreferencesUseCase _getStylePreferences;
  final GetWeatherSettingsUseCase _getWeatherSettings;
  final WatchWardrobeItemsUseCase _watchWardrobe;
  final WatchEventsUseCase _watchEvents;
  final GetWeatherUseCase _getWeather;
  final PrepareOutfitRequestUseCase _prepare;
  final BuildOutfitUseCase _build;
  final RecordSuggestionUseCase _record;

  /// Pace of the "Finding another look…" checklist.
  final Duration restyleStepDuration;

  final _subs = <StreamSubscription<Object?>>[];

  Future<void> load() async {
    await refresh();
    for (final s in _subs) {
      await s.cancel();
    }
    _subs
      ..clear()
      ..add(_watchWardrobe().listen(_onWardrobeChanged))
      ..add(_watchEvents().listen(_onEventsChanged));
  }

  /// Re-reads account, style, weather and unit (e.g. back from Profile).
  Future<void> refresh() async {
    final user =
        (await _getCurrentUser(const NoParams())).fold((_) => null, (u) => u);
    final prefs = (await _getStylePreferences(const NoParams()))
        .fold((_) => null, (p) => p);
    final settings = (await _getWeatherSettings(const NoParams()))
        .getOrElse(() => const WeatherSettingsEntity());
    final weather = (await _getWeather(null)).fold((_) => null, (w) => w);
    if (isClosed) return;
    emit(
      state.copyWith(
        user: user,
        weather: weather,
        unit: settings.unit,
        styleNames: [
          for (final id in prefs?.styleIds ?? const <String>[])
            id[0].toUpperCase() + id.substring(1),
        ],
      ),
    );
  }

  /// "Try another": runs the two visible checks, then shows the next look.
  Future<void> tryAnother() async {
    if (state.status != HomeStatus.ready) return;
    emit(state.copyWith(status: HomeStatus.restyling, restyleStep: 0));
    await Future<void>.delayed(restyleStepDuration);
    if (isClosed) return;
    emit(state.copyWith(restyleStep: 1));
    await Future<void>.delayed(restyleStepDuration);
    if (isClosed) return;
    emit(state.copyWith(restyleStep: 2));
    await _suggest(attempt: state.attempt + 1, isNew: true);
  }

  Future<void> _onWardrobeChanged(List<ClothingItemEntity> items) async {
    emit(state.copyWith(wardrobe: items));
    if (items.length < HomeState.piecesToUnlock) {
      emit(state.copyWith(status: HomeStatus.firstRun));
      return;
    }
    await _suggest(attempt: state.attempt, isNew: state.isNewSuggestion);
  }

  Future<void> _onEventsChanged(List<EventEntity> events) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final upcoming = events
        .where((e) => !e.start.isBefore(today))
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final previousToday = state.todaysEvent;
    emit(state.copyWith(upcoming: upcoming));
    // Only re-dress when today's plan changed.
    if (state.todaysEvent?.id != previousToday?.id &&
        state.wardrobe.length >= HomeState.piecesToUnlock) {
      await _suggest(attempt: 0, isNew: false);
    }
  }

  Future<void> _suggest({required int attempt, required bool isNew}) async {
    if (state.wardrobe.length < HomeState.piecesToUnlock) return;
    final event = state.todaysEvent;
    final prepared = await _prepare(
      PrepareOutfitParams(
        occasion: event?.occasion ?? Occasion.everyday,
        date: event?.start,
        evening: event?.isEvening ?? false,
        context: event?.outfitContext,
        dressCode: event?.dressCode ?? DressCode.notSure,
      ),
    );
    if (isClosed) return;
    final request = prepared.fold((_) => null, (r) => r);
    if (request == null) {
      emit(state.copyWith(status: HomeStatus.incomplete));
      return;
    }
    final result = await _build(request.copyWith(attempt: attempt));
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: HomeStatus.incomplete,
          message: () => failure.message,
        ),
      ),
      (outfit) async {
        emit(
          state.copyWith(
            status: HomeStatus.ready,
            outfit: outfit,
            attempt: attempt,
            isNewSuggestion: isNew,
            weather: request.weather,
            message: () => null,
          ),
        );
        final w = request.weather;
        await _record(
          OutfitLogParams(
            outfit: outfit,
            context: '${outfit.context ?? outfit.occasion.label} · '
                '${w.temperature.degrees(state.unit)}',
          ),
        );
      },
    );
  }

  @override
  Future<void> close() async {
    for (final s in _subs) {
      await s.cancel();
    }
    return super.close();
  }
}
