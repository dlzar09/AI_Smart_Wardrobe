import 'package:equatable/equatable.dart';

import '../../../weather/domain/entities/weather_entity.dart';

/// Profile → Notifications. Times are minutes after midnight.
class NotificationSettingsEntity extends Equatable {
  const NotificationSettingsEntity({
    this.dailyOutfit = true,
    this.weatherAlerts = true,
    this.eventReminders = true,
    this.rotationNudges = false,
    this.stylistTips = false,
    this.productNews = false,
    this.dailyTime = 7 * 60 + 30,
    this.quietStart = 22 * 60,
    this.quietEnd = 7 * 60,
  });

  final bool dailyOutfit;
  final bool weatherAlerts;
  final bool eventReminders;
  final bool rotationNudges;
  final bool stylistTips;
  final bool productNews;
  final int dailyTime;
  final int quietStart;
  final int quietEnd;

  NotificationSettingsEntity copyWith({
    bool? dailyOutfit,
    bool? weatherAlerts,
    bool? eventReminders,
    bool? rotationNudges,
    bool? stylistTips,
    bool? productNews,
    int? dailyTime,
    int? quietStart,
    int? quietEnd,
  }) =>
      NotificationSettingsEntity(
        dailyOutfit: dailyOutfit ?? this.dailyOutfit,
        weatherAlerts: weatherAlerts ?? this.weatherAlerts,
        eventReminders: eventReminders ?? this.eventReminders,
        rotationNudges: rotationNudges ?? this.rotationNudges,
        stylistTips: stylistTips ?? this.stylistTips,
        productNews: productNews ?? this.productNews,
        dailyTime: dailyTime ?? this.dailyTime,
        quietStart: quietStart ?? this.quietStart,
        quietEnd: quietEnd ?? this.quietEnd,
      );

  @override
  List<Object?> get props => [
        dailyOutfit,
        weatherAlerts,
        eventReminders,
        rotationNudges,
        stylistTips,
        productNews,
        dailyTime,
        quietStart,
        quietEnd,
      ];
}

/// "How do you usually feel?"
enum TemperatureFeel { runsCold, neutral, runsWarm }

/// Profile → Weather & location (the city itself lives in style preferences).
class WeatherSettingsEntity extends Equatable {
  const WeatherSettingsEntity({
    this.unit = TemperatureUnit.celsius,
    this.feel = TemperatureFeel.neutral,
    this.commute = const {'Walking'},
    this.useFeelsLike = true,
  });

  final TemperatureUnit unit;
  final TemperatureFeel feel;

  /// "Walking", "Public transport", "Car", "Bike".
  final Set<String> commute;
  final bool useFeelsLike;

  static const commuteOptions = ['Walking', 'Public transport', 'Car', 'Bike'];

  /// Degrees the stylist adds to the forecast before dressing you.
  int get comfortOffset => switch (feel) {
        TemperatureFeel.runsCold => -3,
        TemperatureFeel.neutral => 0,
        TemperatureFeel.runsWarm => 3,
      };

  WeatherSettingsEntity copyWith({
    TemperatureUnit? unit,
    TemperatureFeel? feel,
    Set<String>? commute,
    bool? useFeelsLike,
  }) =>
      WeatherSettingsEntity(
        unit: unit ?? this.unit,
        feel: feel ?? this.feel,
        commute: commute ?? this.commute,
        useFeelsLike: useFeelsLike ?? this.useFeelsLike,
      );

  @override
  List<Object?> get props => [unit, feel, commute, useFeelsLike];
}
