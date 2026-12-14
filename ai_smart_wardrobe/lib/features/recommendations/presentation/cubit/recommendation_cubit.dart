import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../favorites/domain/usecases/save_outfit_usecase.dart';
import '../../../outfits/domain/entities/formality.dart';
import '../../../outfits/domain/entities/occasion.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import '../../../outfits/domain/entities/outfit_failure.dart';
import '../../../outfits/domain/entities/outfit_request.dart';
import '../../../outfits/domain/usecases/build_outfit_usecase.dart';
import '../../../outfits/domain/usecases/get_alternatives_usecase.dart';
import '../../../outfits/domain/usecases/prepare_outfit_request_usecase.dart';
import '../../../outfits/domain/usecases/rank_additions_usecase.dart';
import '../../../outfits/domain/usecases/rank_replacements_usecase.dart';
import '../../../outfits/domain/usecases/rescore_outfit_usecase.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../../weather/domain/entities/weather_entity.dart';
import '../../../weather/domain/usecases/get_weather_usecase.dart';

part 'recommendation_state.dart';

/// 05 · AI Outfit Recommendations: occasion picker → generating → result
/// (swap, add, regenerate, save) → alternatives / incomplete.
class RecommendationCubit extends Cubit<RecommendationState> {
  RecommendationCubit({
    required PrepareOutfitRequestUseCase prepareRequest,
    required BuildOutfitUseCase buildOutfit,
    required GetAlternativesUseCase getAlternatives,
    required RankReplacementsUseCase rankReplacements,
    required RankAdditionsUseCase rankAdditions,
    required RescoreOutfitUseCase rescore,
    required SaveOutfitUseCase saveOutfit,
    required GetWeatherUseCase getWeather,
    this.stepDuration = const Duration(milliseconds: 750),
  })  : _prepare = prepareRequest,
        _build = buildOutfit,
        _alternatives = getAlternatives,
        _replacements = rankReplacements,
        _additions = rankAdditions,
        _rescore = rescore,
        _save = saveOutfit,
        _getWeather = getWeather,
        super(const RecommendationState());

  final PrepareOutfitRequestUseCase _prepare;
  final BuildOutfitUseCase _build;
  final GetAlternativesUseCase _alternatives;
  final RankReplacementsUseCase _replacements;
  final RankAdditionsUseCase _additions;
  final RescoreOutfitUseCase _rescore;
  final SaveOutfitUseCase _save;
  final GetWeatherUseCase _getWeather;

  /// Loads today's forecast for the intro line.
  Future<void> init({Occasion? occasion}) async {
    if (occasion != null) emit(state.copyWith(occasion: occasion));
    final weather = await _getWeather(null);
    weather.fold((_) {}, (w) => emit(state.copyWith(weather: w)));
  }

  /// Pace of the "Styling your …" checklist.
  final Duration stepDuration;

  void selectOccasion(Occasion occasion) =>
      emit(state.copyWith(occasion: occasion));

  void selectWhen(StyleWhen when, {DateTime? date}) =>
      emit(state.copyWith(when: when, date: () => date ?? state.date));

  /// "Style me".
  Future<void> styleMe() async {
    final now = DateTime.now();
    final (date, evening) = switch (state.when) {
      StyleWhen.now => (now, now.hour >= 18),
      StyleWhen.tonight => (now, true),
      StyleWhen.tomorrow => (now.add(const Duration(days: 1)), false),
      StyleWhen.date => (state.date ?? now, false),
    };
    emit(
      state.copyWith(
        status: RecommendationStatus.generating,
        completedSteps: 0,
        saved: false,
        alternatives: const [],
        incomplete: () => null,
        message: () => null,
      ),
    );
    final prepared = await _prepare(
      PrepareOutfitParams(
        occasion: state.occasion,
        date: date,
        evening: evening,
        context: state.whenLabel,
      ),
    );
    await prepared.fold(
      (failure) async => emit(
        state.copyWith(
          status: RecommendationStatus.failure,
          message: () => failure.message,
        ),
      ),
      (request) async {
        final target = request.targetFormality;
        emit(
          state.copyWith(
            request: request,
            shortlisted: request.wardrobe
                .where((i) => (itemFormality(i) - target).abs() <= 1.2)
                .length,
          ),
        );
        for (var step = 1; step <= 3; step++) {
          await Future<void>.delayed(stepDuration);
          if (isClosed) return;
          emit(state.copyWith(completedSteps: step));
        }
        await _finishBuild(request);
      },
    );
  }

  /// Opens an outfit made elsewhere (Home's "Today's outfit").
  Future<void> openOutfit(OutfitEntity outfit) async {
    final context = outfit.context?.toLowerCase() ?? '';
    final evening = context.contains('tonight') ||
        RegExp(r'\b([5-9]|1[01])(:\d\d)?\s*pm').hasMatch(context);
    emit(
      state.copyWith(
        status: RecommendationStatus.ready,
        occasion: outfit.occasion,
        when: evening ? StyleWhen.tonight : StyleWhen.now,
        outfit: outfit,
      ),
    );
    final prepared = await _prepare(
      PrepareOutfitParams(
        occasion: outfit.occasion,
        context: outfit.context,
        evening: evening,
      ),
    );
    prepared.fold((_) {}, (request) => emit(state.copyWith(request: request)));
  }

  /// "Regenerate": the next-best look for the same request.
  Future<void> regenerate() async {
    final request = state.request;
    if (request == null) return;
    emit(state.copyWith(status: RecommendationStatus.generating, saved: false));
    await Future<void>.delayed(stepDuration);
    await _finishBuild(request.copyWith(attempt: request.attempt + 1));
  }

  /// "Allow near-matches" on the incomplete screen.
  Future<void> relaxDressCode(bool relax) async {
    final request = state.request;
    if (request == null) return;
    await _finishBuild(request.copyWith(relaxDressCode: relax));
  }

  /// "Show closest outfit".
  void showClosest() {
    final closest = state.incomplete?.closest;
    if (closest == null) return;
    emit(state.copyWith(status: RecommendationStatus.ready, outfit: closest));
  }

  List<ScoredItem> replacementsFor(ClothingItemEntity piece) {
    final outfit = state.outfit;
    final request = state.request;
    if (outfit == null || request == null) return const [];
    return _replacements(outfit, piece, request);
  }

  List<ScoredItem> additions({ClothingCategory? category}) {
    final outfit = state.outfit;
    final request = state.request;
    if (outfit == null || request == null) return const [];
    return _additions(outfit, request, category: category);
  }

  void swap(ClothingItemEntity piece, ClothingItemEntity replacement) {
    final outfit = state.outfit;
    final request = state.request;
    if (outfit == null || request == null) return;
    final items = [
      for (final i in outfit.items) i.id == piece.id ? replacement : i,
    ];
    emit(state.copyWith(outfit: _rescore(outfit, items, request), saved: false));
  }

  void addPiece(ClothingItemEntity piece) {
    final outfit = state.outfit;
    final request = state.request;
    if (outfit == null || request == null) return;
    emit(
      state.copyWith(
        outfit: _rescore(outfit, [...outfit.items, piece], request),
        saved: false,
      ),
    );
  }

  void loadAlternatives() {
    final request = state.request;
    if (request == null) return;
    emit(state.copyWith(alternatives: _alternatives(request)));
  }

  /// "Wear this" on an alternative: it becomes the current outfit.
  void choose(OutfitEntity outfit) =>
      emit(state.copyWith(outfit: outfit, saved: false));

  Future<void> save() async {
    final outfit = state.outfit;
    if (outfit == null || state.saved) return;
    final result = await _save(outfit);
    result.fold(
      (failure) => emit(state.copyWith(message: () => failure.message)),
      (_) => emit(state.copyWith(saved: true)),
    );
  }

  void clearMessage() => emit(state.copyWith(message: () => null));

  Future<void> _finishBuild(OutfitRequest request) async {
    final result = await _build(request);
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: failure is IncompleteOutfitFailure
              ? RecommendationStatus.incomplete
              : RecommendationStatus.failure,
          request: request,
          incomplete: () =>
              failure is IncompleteOutfitFailure ? failure : null,
          message: () => failure.message,
        ),
      ),
      (outfit) => emit(
        state.copyWith(
          status: RecommendationStatus.ready,
          request: request,
          outfit: outfit,
          completedSteps: 4,
          incomplete: () => null,
          message: () => null,
        ),
      ),
    );
  }
}
