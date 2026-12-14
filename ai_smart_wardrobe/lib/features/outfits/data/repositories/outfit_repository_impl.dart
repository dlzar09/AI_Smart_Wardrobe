import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../profile/domain/entities/profile_settings_entity.dart';
import '../../../profile/domain/repositories/profile_settings_repository.dart';
import '../../../setup/domain/entities/style_preferences_entity.dart';
import '../../../setup/domain/repositories/setup_repository.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../../wardrobe/domain/repositories/wardrobe_repository.dart';
import '../../../weather/domain/repositories/weather_repository.dart';
import '../../domain/entities/occasion.dart';
import '../../domain/entities/outfit_entity.dart';
import '../../domain/entities/outfit_request.dart';
import '../../domain/repositories/outfit_repository.dart';
import '../datasources/outfit_engine.dart';

class OutfitRepositoryImpl implements OutfitRepository {
  const OutfitRepositoryImpl({
    required OutfitEngine engine,
    required WardrobeRepository wardrobe,
    required WeatherRepository weather,
    required SetupRepository preferences,
    required ProfileSettingsRepository settings,
  })  : _settings = settings,
        _engine = engine,
        _wardrobe = wardrobe,
        _weather = weather,
        _preferences = preferences;

  final OutfitEngine _engine;
  final WardrobeRepository _wardrobe;
  final WeatherRepository _weather;
  final SetupRepository _preferences;
  final ProfileSettingsRepository _settings;

  @override
  Future<Either<Failure, OutfitRequest>> prepare({
    required Occasion occasion,
    DateTime? date,
    bool evening = false,
    String? context,
    DressCode dressCode = DressCode.notSure,
  }) async {
    final items = await _wardrobe.getItems();
    final when = date ?? DateTime.now();
    final forecast = await _weather.forecast(when);
    final prefs = (await _preferences.getPreferences())
        .getOrElse(() => const StylePreferencesEntity());
    final comfort = (await _settings.getWeatherSettings())
        .getOrElse(() => const WeatherSettingsEntity())
        .comfortOffset;
    return items.flatMap(
      (wardrobe) => forecast.map(
        (weather) => OutfitRequest(
          occasion: occasion,
          weather: weather,
          wardrobe: wardrobe,
          when: when,
          context: context,
          dressCode: dressCode,
          preferences: prefs,
          evening: evening,
          comfortOffset: comfort,
        ),
      ),
    );
  }

  @override
  Either<Failure, OutfitEntity> build(OutfitRequest request) {
    try {
      return Right(_engine.build(request));
    } on IncompleteOutfitException catch (e) {
      return Left(e.failure);
    }
  }

  @override
  List<OutfitEntity> alternatives(OutfitRequest request, {int count = 3}) =>
      _engine.alternatives(request, count: count);

  @override
  List<ScoredItem> replacements(
    OutfitEntity outfit,
    ClothingItemEntity piece,
    OutfitRequest request,
  ) =>
      _engine.replacements(outfit, piece, request);

  @override
  List<ScoredItem> additions(
    OutfitEntity outfit,
    OutfitRequest request, {
    ClothingCategory? category,
  }) =>
      _engine.additions(outfit, request, category: category);

  @override
  OutfitEntity rescore(
    OutfitEntity outfit,
    List<ClothingItemEntity> items,
    OutfitRequest request,
  ) =>
      _engine.rescore(outfit, items, request);
}
