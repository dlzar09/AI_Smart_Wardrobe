import 'package:ai_smart_wardrobe/core/usecases/usecase.dart';
import 'package:ai_smart_wardrobe/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:ai_smart_wardrobe/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:ai_smart_wardrobe/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:ai_smart_wardrobe/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:ai_smart_wardrobe/features/home/data/datasources/outfit_engine_datasource.dart';
import 'package:ai_smart_wardrobe/features/home/data/datasources/weather_datasource.dart';
import 'package:ai_smart_wardrobe/features/home/data/repositories/home_repository_impl.dart';
import 'package:ai_smart_wardrobe/features/home/domain/usecases/get_weather_usecase.dart';
import 'package:ai_smart_wardrobe/features/home/domain/usecases/suggest_outfit_usecase.dart';
import 'package:ai_smart_wardrobe/features/home/presentation/cubit/home_cubit.dart';
import 'package:ai_smart_wardrobe/features/setup/data/datasources/setup_local_datasource.dart';
import 'package:ai_smart_wardrobe/features/setup/data/repositories/setup_repository_impl.dart';
import 'package:ai_smart_wardrobe/features/setup/domain/usecases/get_style_preferences_usecase.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/data/datasources/clothing_analysis_datasource.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/data/datasources/image_storage_datasource.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/data/datasources/wardrobe_local_datasource.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/data/repositories/wardrobe_repository_impl.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/usecases/load_sample_wardrobe_usecase.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/usecases/watch_wardrobe_items_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late HomeCubit cubit;
  late WardrobeRepositoryImpl wardrobe;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'style_preferences': '{"style_ids":["minimal","classic"],"city":"Lyon"}',
    });
    final prefs = await SharedPreferences.getInstance();
    wardrobe = WardrobeRepositoryImpl(
      localDataSource: WardrobeLocalDataSourceImpl(prefs),
      imageStorage: ImageStorageDataSourceImpl(),
      analysis: LocalClothingAnalysisDataSource(),
    );
    final home = HomeRepositoryImpl(
      weather: SampleWeatherDataSource(),
      outfitEngine: RuleBasedOutfitEngine(),
    );
    cubit = HomeCubit(
      getCurrentUser: GetCurrentUserUseCase(
        AuthRepositoryImpl(
          remoteDataSource: FakeAuthRemoteDataSource(),
          localDataSource: AuthLocalDataSourceImpl(prefs),
        ),
      ),
      getStylePreferences: GetStylePreferencesUseCase(
        SetupRepositoryImpl(SetupLocalDataSourceImpl(prefs)),
      ),
      watchWardrobe: WatchWardrobeItemsUseCase(wardrobe),
      getWeather: GetWeatherUseCase(home),
      suggestOutfit: SuggestOutfitUseCase(home),
      restyleStepDuration: Duration.zero,
    );
  });

  tearDown(() => cubit.close());

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 10));

  test('empty wardrobe shows first run with setup choices and city', () async {
    await cubit.load();
    await settle();
    expect(cubit.state.status, HomeStatus.firstRun);
    expect(cubit.state.styleNames, ['Minimal', 'Classic']);
    expect(cubit.state.weather?.city, 'Lyon');
    expect(cubit.state.piecesMissing, 5);
  });

  test('adding the sample wardrobe unlocks today\'s outfit', () async {
    await cubit.load();
    await settle();
    await LoadSampleWardrobeUseCase(wardrobe)(const NoParams());
    await settle();
    expect(cubit.state.status, HomeStatus.ready);
    expect(cubit.state.outfit, isNotNull);
    expect(cubit.state.isNewSuggestion, isFalse);
  });

  test('try another goes through restyling to a new suggestion', () async {
    await LoadSampleWardrobeUseCase(wardrobe)(const NoParams());
    await cubit.load();
    await settle();
    final first = cubit.state.outfit;
    final statuses = <HomeStatus>[];
    final sub = cubit.stream.listen((s) => statuses.add(s.status));
    await cubit.tryAnother();
    await sub.cancel();
    expect(statuses, contains(HomeStatus.restyling));
    expect(cubit.state.status, HomeStatus.ready);
    expect(cubit.state.isNewSuggestion, isTrue);
    expect(cubit.state.outfit, isNot(equals(first)));
  });
}
