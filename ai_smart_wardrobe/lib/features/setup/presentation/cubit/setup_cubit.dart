import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/style_option_entity.dart';
import '../../domain/entities/style_preferences_entity.dart';
import '../../domain/usecases/get_setup_options_usecase.dart';
import '../../domain/usecases/save_style_preferences_usecase.dart';

part 'setup_state.dart';

/// Shared by the four personalisation steps (Style, Colors, Location,
/// First upload); provided once around the whole setup flow.
class SetupCubit extends Cubit<SetupState> {
  SetupCubit({
    required GetSetupOptionsUseCase getOptions,
    required SaveStylePreferencesUseCase savePreferences,
  })  : _getOptions = getOptions,
        _savePreferences = savePreferences,
        super(const SetupState());

  final GetSetupOptionsUseCase _getOptions;
  final SaveStylePreferencesUseCase _savePreferences;

  Future<void> load() async {
    final result = await _getOptions(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: SetupStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (options) =>
          emit(state.copyWith(status: SetupStatus.ready, options: options)),
    );
  }

  /// Step 1: pick up to three styles.
  void toggleStyle(String id) {
    final ids = [...state.preferences.styleIds];
    if (ids.contains(id)) {
      ids.remove(id);
    } else if (state.canSelectMoreStyles) {
      ids.add(id);
    } else {
      return;
    }
    _updatePreferences(styleIds: ids);
  }

  /// Step 2: favorite colors.
  void toggleFavoriteColor(String id) {
    final ids = [...state.preferences.favoriteColorIds];
    ids.contains(id) ? ids.remove(id) : ids.add(id);
    _updatePreferences(favoriteColorIds: ids);
  }

  /// Step 2: colors to avoid.
  void toggleAvoidColor(String color) {
    final colors = [...state.preferences.avoidColors];
    colors.contains(color) ? colors.remove(color) : colors.add(color);
    _updatePreferences(avoidColors: colors);
  }

  /// Step 3: "Allow location access".
  void allowDeviceLocation() =>
      _updatePreferences(useDeviceLocation: true, city: null);

  /// Step 3: "Enter city manually".
  void setCity(String city) =>
      _updatePreferences(useDeviceLocation: false, city: city.trim());

  /// Step 4 (or Skip on step 4): save everything and finish.
  Future<void> finish() async {
    if (state.status == SetupStatus.saving) return;
    emit(state.copyWith(status: SetupStatus.saving));
    final result = await _savePreferences(state.preferences);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: SetupStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(state.copyWith(status: SetupStatus.completed)),
    );
  }

  void _updatePreferences({
    List<String>? styleIds,
    List<String>? favoriteColorIds,
    List<String>? avoidColors,
    bool? useDeviceLocation,
    Object? city = _keep,
  }) {
    final current = state.preferences;
    emit(
      state.copyWith(
        status: SetupStatus.ready,
        preferences: StylePreferencesEntity(
          styleIds: styleIds ?? current.styleIds,
          favoriteColorIds: favoriteColorIds ?? current.favoriteColorIds,
          avoidColors: avoidColors ?? current.avoidColors,
          useDeviceLocation: useDeviceLocation ?? current.useDeviceLocation,
          city: identical(city, _keep) ? current.city : city as String?,
        ),
      ),
    );
  }

  static const Object _keep = Object();
}
