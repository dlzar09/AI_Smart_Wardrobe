import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../setup/domain/entities/style_option_entity.dart';
import '../../../setup/domain/entities/style_preferences_entity.dart';
import '../../../setup/domain/usecases/get_setup_options_usecase.dart';
import '../../../setup/domain/usecases/get_style_preferences_usecase.dart';
import '../../../setup/domain/usecases/save_style_preferences_usecase.dart';
import '../../../weather/domain/entities/weather_entity.dart';
import '../../../weather/domain/usecases/get_weather_usecase.dart';
import '../../domain/entities/profile_settings_entity.dart';
import '../../domain/usecases/get_notification_settings_usecase.dart';
import '../../domain/usecases/get_weather_settings_usecase.dart';
import '../../domain/usecases/save_notification_settings_usecase.dart';
import '../../domain/usecases/save_weather_settings_usecase.dart';

// ── Style preferences ────────────────────────────────────────────────────────

class StylePreferencesState extends Equatable {
  const StylePreferencesState({
    this.loaded = false,
    this.preferences = const StylePreferencesEntity(),
    this.colors = const [],
    this.avoidOptions = const [],
    this.saved = false,
  });

  /// Profile offers two more directions than setup's six photo cards.
  static const styles = [
    'minimal', 'classic', 'romantic', 'edgy', 'business', 'evening',
    'streetwear', 'bohemian',
  ];

  final bool loaded;
  final StylePreferencesEntity preferences;
  final List<ColorOptionEntity> colors;
  final List<String> avoidOptions;
  final bool saved;

  StylePreferencesState copyWith({
    bool? loaded,
    StylePreferencesEntity? preferences,
    List<ColorOptionEntity>? colors,
    List<String>? avoidOptions,
    bool? saved,
  }) =>
      StylePreferencesState(
        loaded: loaded ?? this.loaded,
        preferences: preferences ?? this.preferences,
        colors: colors ?? this.colors,
        avoidOptions: avoidOptions ?? this.avoidOptions,
        saved: saved ?? this.saved,
      );

  @override
  List<Object?> get props => [loaded, preferences, colors, avoidOptions, saved];
}

/// 08 · 04 Profile — Style Preferences.
class StylePreferencesCubit extends Cubit<StylePreferencesState> {
  StylePreferencesCubit({
    required GetStylePreferencesUseCase getPreferences,
    required GetSetupOptionsUseCase getOptions,
    required SaveStylePreferencesUseCase savePreferences,
  })  : _get = getPreferences,
        _options = getOptions,
        _save = savePreferences,
        super(const StylePreferencesState());

  final GetStylePreferencesUseCase _get;
  final GetSetupOptionsUseCase _options;
  final SaveStylePreferencesUseCase _save;

  Future<void> load() async {
    final prefs = (await _get(const NoParams()))
        .getOrElse(() => const StylePreferencesEntity());
    final options = (await _options(const NoParams())).fold((_) => null, (o) => o);
    emit(
      state.copyWith(
        loaded: true,
        preferences: prefs,
        colors: options?.colors ?? const [],
        avoidOptions: options?.avoidColors ?? const [],
      ),
    );
  }

  List<String> _toggle(List<String> list, String v) =>
      list.contains(v) ? ([...list]..remove(v)) : [...list, v];

  void toggleStyle(String id) => _update(
        state.preferences.copyWith(styleIds: _toggle(state.preferences.styleIds, id)),
      );

  void toggleColor(String id) => _update(
        state.preferences.copyWith(
          favoriteColorIds: _toggle(state.preferences.favoriteColorIds, id),
        ),
      );

  void toggleAvoid(String c) => _update(
        state.preferences.copyWith(
          avoidColors: _toggle(state.preferences.avoidColors, c),
        ),
      );

  void setFit(PreferredFit fit) => _update(state.preferences.copyWith(fit: fit));

  void setFlatShoes(bool v) =>
      _update(state.preferences.copyWith(flatShoesOnWeekdays: v));

  void setAvoidWool(bool v) =>
      _update(state.preferences.copyWith(avoidWoolNextToSkin: v));

  void _update(StylePreferencesEntity p) =>
      emit(state.copyWith(preferences: p, saved: false));

  Future<void> save() async {
    final result = await _save(state.preferences);
    result.fold((_) {}, (_) => emit(state.copyWith(saved: true)));
  }
}

// ── Notifications ────────────────────────────────────────────────────────────

/// 08 · 05 Profile — Notifications. Saves on every change.
class NotificationsCubit extends Cubit<NotificationSettingsEntity?> {
  NotificationsCubit({
    required GetNotificationSettingsUseCase getSettings,
    required SaveNotificationSettingsUseCase saveSettings,
  })  : _get = getSettings,
        _save = saveSettings,
        super(null);

  final GetNotificationSettingsUseCase _get;
  final SaveNotificationSettingsUseCase _save;

  Future<void> load() async => emit(
        (await _get(const NoParams()))
            .getOrElse(() => const NotificationSettingsEntity()),
      );

  Future<void> update(NotificationSettingsEntity settings) async {
    emit(settings);
    await _save(settings);
  }
}

// ── Weather & location ───────────────────────────────────────────────────────

class WeatherLocationState extends Equatable {
  const WeatherLocationState({
    this.settings = const WeatherSettingsEntity(),
    this.preferences = const StylePreferencesEntity(),
    this.weather,
    this.loaded = false,
  });

  final WeatherSettingsEntity settings;

  /// City and "use current location" live with the style preferences.
  final StylePreferencesEntity preferences;
  final WeatherEntity? weather;
  final bool loaded;

  WeatherLocationState copyWith({
    WeatherSettingsEntity? settings,
    StylePreferencesEntity? preferences,
    WeatherEntity? weather,
    bool? loaded,
  }) =>
      WeatherLocationState(
        settings: settings ?? this.settings,
        preferences: preferences ?? this.preferences,
        weather: weather ?? this.weather,
        loaded: loaded ?? this.loaded,
      );

  @override
  List<Object?> get props => [settings, preferences, weather, loaded];
}

/// 08 · 06 Profile — Weather & Location. Saves on every change.
class WeatherLocationCubit extends Cubit<WeatherLocationState> {
  WeatherLocationCubit({
    required GetWeatherSettingsUseCase getSettings,
    required SaveWeatherSettingsUseCase saveSettings,
    required GetStylePreferencesUseCase getPreferences,
    required SaveStylePreferencesUseCase savePreferences,
    required GetWeatherUseCase getWeather,
  })  : _getSettings = getSettings,
        _saveSettings = saveSettings,
        _getPrefs = getPreferences,
        _savePrefs = savePreferences,
        _getWeather = getWeather,
        super(const WeatherLocationState());

  final GetWeatherSettingsUseCase _getSettings;
  final SaveWeatherSettingsUseCase _saveSettings;
  final GetStylePreferencesUseCase _getPrefs;
  final SaveStylePreferencesUseCase _savePrefs;
  final GetWeatherUseCase _getWeather;

  Future<void> load() async {
    final settings = (await _getSettings(const NoParams()))
        .getOrElse(() => const WeatherSettingsEntity());
    final prefs =
        (await _getPrefs(const NoParams())).getOrElse(() => const StylePreferencesEntity());
    emit(state.copyWith(settings: settings, preferences: prefs, loaded: true));
    await _refreshWeather();
  }

  Future<void> _refreshWeather() async {
    final w = await _getWeather(null);
    w.fold((_) {}, (weather) => emit(state.copyWith(weather: weather)));
  }

  Future<void> updateSettings(WeatherSettingsEntity s) async {
    emit(state.copyWith(settings: s));
    await _saveSettings(s);
  }

  Future<void> setUseLocation(bool v) async {
    final p = state.preferences.copyWith(useDeviceLocation: v);
    emit(state.copyWith(preferences: p));
    await _savePrefs(p);
  }

  Future<void> setCity(String city) async {
    final p = state.preferences.copyWith(city: () => city.trim());
    emit(state.copyWith(preferences: p));
    await _savePrefs(p);
    await _refreshWeather();
  }
}
