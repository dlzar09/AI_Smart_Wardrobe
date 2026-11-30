part of 'setup_cubit.dart';

enum SetupStatus { loading, ready, saving, completed, failure }

class SetupState extends Equatable {
  const SetupState({
    this.status = SetupStatus.loading,
    this.options = const SetupOptionsEntity(
      styles: [],
      colors: [],
      avoidColors: [],
    ),
    this.preferences = const StylePreferencesEntity(),
    this.errorMessage,
  });

  final SetupStatus status;
  final SetupOptionsEntity options;
  final StylePreferencesEntity preferences;
  final String? errorMessage;

  bool isStyleSelected(String id) => preferences.styleIds.contains(id);

  bool isColorSelected(String id) => preferences.favoriteColorIds.contains(id);

  bool isAvoided(String color) => preferences.avoidColors.contains(color);

  bool get canSelectMoreStyles =>
      preferences.styleIds.length < StylePreferencesEntity.maxStyles;

  SetupState copyWith({
    SetupStatus? status,
    SetupOptionsEntity? options,
    StylePreferencesEntity? preferences,
    String? errorMessage,
  }) =>
      SetupState(
        status: status ?? this.status,
        options: options ?? this.options,
        preferences: preferences ?? this.preferences,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [status, options, preferences, errorMessage];
}
