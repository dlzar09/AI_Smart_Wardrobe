part of 'home_cubit.dart';

enum HomeStatus {
  loading,

  /// Fewer than [HomeState.piecesToUnlock] items: show the first-run card.
  firstRun,

  /// Today's outfit is showing.
  ready,

  /// "Try another" is running ("Finding another look…").
  restyling,

  /// Enough pieces, but not a full outfit (e.g. no bottoms yet).
  incomplete,
}

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.loading,
    this.user,
    this.weather,
    this.wardrobe = const [],
    this.outfit,
    this.attempt = 0,
    this.isNewSuggestion = false,
    this.restyleStep = 0,
    this.styleNames = const [],
    this.message,
    this.upcoming = const [],
    this.unit = TemperatureUnit.celsius,
  });

  static const int piecesToUnlock = 5;

  final HomeStatus status;
  final UserEntity? user;
  final WeatherEntity? weather;
  final List<ClothingItemEntity> wardrobe;
  final OutfitEntity? outfit;
  final int attempt;

  /// True after "Try another" (label reads "New suggestion").
  final bool isNewSuggestion;

  /// 0–2: how many restyling checks are done.
  final int restyleStep;

  /// Style choices from setup, e.g. ["Minimal", "Classic"].
  final List<String> styleNames;

  /// Explains [HomeStatus.incomplete].
  final String? message;

  /// Planner events from today on, soonest first.
  final List<EventEntity> upcoming;
  final TemperatureUnit unit;

  /// Today's event that hasn't finished yet: Home dresses for it.
  EventEntity? get todaysEvent {
    final now = DateTime.now();
    for (final e in upcoming) {
      if (DateUtils.isSameDay(e.start, now) && (e.end ?? e.start).isAfter(now)) {
        return e;
      }
    }
    return null;
  }

  int get newThisWeek => wardrobe
      .where((i) => DateTime.now().difference(i.addedAt).inDays < 7)
      .length;

  int get piecesMissing =>
      (piecesToUnlock - wardrobe.length).clamp(0, piecesToUnlock);

  HomeState copyWith({
    HomeStatus? status,
    UserEntity? user,
    WeatherEntity? weather,
    List<ClothingItemEntity>? wardrobe,
    OutfitEntity? outfit,
    int? attempt,
    bool? isNewSuggestion,
    int? restyleStep,
    List<String>? styleNames,
    String? Function()? message,
    List<EventEntity>? upcoming,
    TemperatureUnit? unit,
  }) =>
      HomeState(
        status: status ?? this.status,
        user: user ?? this.user,
        weather: weather ?? this.weather,
        wardrobe: wardrobe ?? this.wardrobe,
        outfit: outfit ?? this.outfit,
        attempt: attempt ?? this.attempt,
        isNewSuggestion: isNewSuggestion ?? this.isNewSuggestion,
        restyleStep: restyleStep ?? this.restyleStep,
        styleNames: styleNames ?? this.styleNames,
        message: message != null ? message() : this.message,
        upcoming: upcoming ?? this.upcoming,
        unit: unit ?? this.unit,
      );

  @override
  List<Object?> get props => [
        status,
        user,
        weather,
        wardrobe,
        outfit,
        attempt,
        isNewSuggestion,
        restyleStep,
        styleNames,
        message,
        upcoming,
        unit,
      ];
}
