part of 'recommendation_cubit.dart';

/// "When" chips on "What's the occasion?".
enum StyleWhen {
  now('Now'),
  tonight('Tonight'),
  tomorrow('Tomorrow'),
  date('Pick a date');

  const StyleWhen(this.label);

  final String label;
}

enum RecommendationStatus { choosing, generating, ready, incomplete, failure }

class RecommendationState extends Equatable {
  const RecommendationState({
    this.status = RecommendationStatus.choosing,
    this.occasion = Occasion.dateNight,
    this.when = StyleWhen.tonight,
    this.date,
    this.request,
    this.outfit,
    this.completedSteps = 0,
    this.shortlisted = 0,
    this.saved = false,
    this.alternatives = const [],
    this.incomplete,
    this.message,
    this.weather,
  });

  /// The four checks on "Styling your date night…".
  List<String> steps(int temperature, int evening) => [
        '${when == StyleWhen.tonight ? 'Checking tonight’s' : 'Checking the'} '
            'forecast · $temperature° → $evening°',
        'Shortlisting $shortlisted pieces that suit ${occasion.lower}',
        'Balancing colors & silhouettes',
        'Writing your stylist notes',
      ];

  final RecommendationStatus status;
  final Occasion occasion;
  final StyleWhen when;

  /// Used with [StyleWhen.date].
  final DateTime? date;
  final OutfitRequest? request;
  final OutfitEntity? outfit;
  final int completedSteps;
  final int shortlisted;
  final bool saved;
  final List<OutfitEntity> alternatives;
  final IncompleteOutfitFailure? incomplete;
  final String? message;

  /// Today's forecast (intro line on the occasion picker).
  final WeatherEntity? weather;

  /// "Tonight · 7:30 PM", "Tomorrow", "Sat 5 Dec".
  String get whenLabel => switch (when) {
        StyleWhen.now => 'Now',
        StyleWhen.tonight => 'Tonight · 7:30 PM',
        StyleWhen.tomorrow => 'Tomorrow',
        StyleWhen.date =>
          date == null ? 'Pick a date' : DateFormat('EEE d MMM').format(date!),
      };

  RecommendationState copyWith({
    RecommendationStatus? status,
    Occasion? occasion,
    StyleWhen? when,
    DateTime? Function()? date,
    OutfitRequest? request,
    OutfitEntity? outfit,
    int? completedSteps,
    int? shortlisted,
    bool? saved,
    List<OutfitEntity>? alternatives,
    IncompleteOutfitFailure? Function()? incomplete,
    String? Function()? message,
    WeatherEntity? weather,
  }) =>
      RecommendationState(
        status: status ?? this.status,
        occasion: occasion ?? this.occasion,
        when: when ?? this.when,
        date: date != null ? date() : this.date,
        request: request ?? this.request,
        outfit: outfit ?? this.outfit,
        completedSteps: completedSteps ?? this.completedSteps,
        shortlisted: shortlisted ?? this.shortlisted,
        saved: saved ?? this.saved,
        alternatives: alternatives ?? this.alternatives,
        incomplete: incomplete != null ? incomplete() : this.incomplete,
        message: message != null ? message() : this.message,
        weather: weather ?? this.weather,
      );

  @override
  List<Object?> get props => [
        status,
        occasion,
        when,
        date,
        request,
        outfit,
        completedSteps,
        shortlisted,
        saved,
        alternatives,
        incomplete,
        message,
        weather,
      ];
}
