import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/domain/usecases/get_current_user_usecase.dart';
import '../../../setup/domain/usecases/get_style_preferences_usecase.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../../wardrobe/domain/usecases/watch_wardrobe_items_usecase.dart';
import '../../domain/entities/outfit_entity.dart';
import '../../domain/entities/weather_entity.dart';
import '../../domain/usecases/get_weather_usecase.dart';
import '../../domain/usecases/suggest_outfit_usecase.dart';

part 'home_state.dart';

/// 03 · Home Dashboard. Rebuilds today's outfit whenever the wardrobe changes.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required GetCurrentUserUseCase getCurrentUser,
    required GetStylePreferencesUseCase getStylePreferences,
    required WatchWardrobeItemsUseCase watchWardrobe,
    required GetWeatherUseCase getWeather,
    required SuggestOutfitUseCase suggestOutfit,
    this.restyleStepDuration = const Duration(milliseconds: 700),
  })  : _getCurrentUser = getCurrentUser,
        _getStylePreferences = getStylePreferences,
        _watchWardrobe = watchWardrobe,
        _getWeather = getWeather,
        _suggestOutfit = suggestOutfit,
        super(const HomeState());

  final GetCurrentUserUseCase _getCurrentUser;
  final GetStylePreferencesUseCase _getStylePreferences;
  final WatchWardrobeItemsUseCase _watchWardrobe;
  final GetWeatherUseCase _getWeather;
  final SuggestOutfitUseCase _suggestOutfit;

  /// Pace of the "Finding another look…" checklist.
  final Duration restyleStepDuration;

  StreamSubscription<List<ClothingItemEntity>>? _wardrobeSub;

  Future<void> load() async {
    final user =
        (await _getCurrentUser(const NoParams())).fold((_) => null, (u) => u);
    final prefs = (await _getStylePreferences(const NoParams()))
        .fold((_) => null, (p) => p);
    final weather =
        (await _getWeather(prefs?.city)).fold((_) => null, (w) => w);

    emit(
      state.copyWith(
        user: user,
        weather: weather,
        styleNames: [
          for (final id in prefs?.styleIds ?? const <String>[])
            id[0].toUpperCase() + id.substring(1),
        ],
      ),
    );

    await _wardrobeSub?.cancel();
    _wardrobeSub = _watchWardrobe().listen(_onWardrobeChanged);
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

  Future<void> _suggest({required int attempt, required bool isNew}) async {
    final weather = state.weather;
    if (weather == null) return;
    final result = await _suggestOutfit(
      SuggestOutfitParams(
        wardrobe: state.wardrobe,
        weather: weather,
        attempt: attempt,
      ),
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: HomeStatus.incomplete,
          message: () => failure.message,
        ),
      ),
      (outfit) => emit(
        state.copyWith(
          status: HomeStatus.ready,
          outfit: outfit,
          attempt: attempt,
          isNewSuggestion: isNew,
          message: () => null,
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _wardrobeSub?.cancel();
    return super.close();
  }
}
