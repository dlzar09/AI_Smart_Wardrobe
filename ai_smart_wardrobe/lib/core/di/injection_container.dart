import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/sign_in_usecase.dart';
import '../../features/auth/domain/usecases/sign_out_usecase.dart';
import '../../features/auth/domain/usecases/sign_up_usecase.dart';
import '../../features/auth/domain/usecases/social_sign_in_usecase.dart';
import '../../features/auth/presentation/cubit/sign_in_cubit.dart';
import '../../features/auth/presentation/cubit/sign_up_cubit.dart';
import '../../features/home/data/datasources/outfit_engine_datasource.dart';
import '../../features/home/data/datasources/weather_datasource.dart';
import '../../features/home/data/repositories/home_repository_impl.dart';
import '../../features/home/domain/repositories/home_repository.dart';
import '../../features/home/domain/usecases/get_weather_usecase.dart';
import '../../features/home/domain/usecases/suggest_outfit_usecase.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/profile/presentation/cubit/profile_cubit.dart';
import '../../features/wardrobe/data/datasources/clothing_analysis_datasource.dart';
import '../../features/wardrobe/data/datasources/image_storage_datasource.dart';
import '../../features/wardrobe/data/datasources/wardrobe_local_datasource.dart';
import '../../features/wardrobe/data/repositories/wardrobe_repository_impl.dart';
import '../../features/wardrobe/domain/repositories/wardrobe_repository.dart';
import '../../features/wardrobe/domain/usecases/analyze_clothing_image_usecase.dart';
import '../../features/wardrobe/domain/usecases/delete_clothing_item_usecase.dart';
import '../../features/wardrobe/domain/usecases/get_clothing_item_usecase.dart';
import '../../features/wardrobe/domain/usecases/get_wardrobe_items_usecase.dart';
import '../../features/wardrobe/domain/usecases/load_sample_wardrobe_usecase.dart';
import '../../features/wardrobe/domain/usecases/save_clothing_item_usecase.dart';
import '../../features/wardrobe/domain/usecases/store_clothing_image_usecase.dart';
import '../../features/wardrobe/domain/usecases/toggle_favorite_usecase.dart';
import '../../features/wardrobe/domain/usecases/watch_wardrobe_items_usecase.dart';
import '../../features/wardrobe/presentation/cubit/add_item_cubit.dart';
import '../../features/wardrobe/presentation/cubit/clothing_detail_cubit.dart';
import '../../features/wardrobe/presentation/cubit/item_form_cubit.dart';
import '../../features/wardrobe/presentation/cubit/wardrobe_cubit.dart';
import '../../features/onboarding/data/datasources/onboarding_local_datasource.dart';
import '../../features/onboarding/data/repositories/onboarding_repository_impl.dart';
import '../../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../../features/onboarding/domain/usecases/check_onboarding_completed_usecase.dart';
import '../../features/onboarding/domain/usecases/complete_onboarding_usecase.dart';
import '../../features/onboarding/domain/usecases/get_onboarding_pages_usecase.dart';
import '../../features/onboarding/presentation/cubit/onboarding_cubit.dart';
import '../../features/onboarding/presentation/cubit/splash_cubit.dart';
import '../../features/setup/data/datasources/setup_local_datasource.dart';
import '../../features/setup/data/repositories/setup_repository_impl.dart';
import '../../features/setup/domain/repositories/setup_repository.dart';
import '../../features/setup/domain/usecases/check_setup_completed_usecase.dart';
import '../../features/setup/domain/usecases/get_setup_options_usecase.dart';
import '../../features/setup/domain/usecases/get_style_preferences_usecase.dart';
import '../../features/setup/domain/usecases/save_style_preferences_usecase.dart';
import '../../features/setup/presentation/cubit/setup_cubit.dart';
import '../network/api_client.dart';
import '../network/api_endpoints.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // External
  final prefs = await SharedPreferences.getInstance();
  sl
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerLazySingleton<ApiClient>(ApiClient.new);

  _initOnboarding();
  _initAuth();
  _initSetup();
  _initWardrobe();
  _initHome();
  _initProfile();
}

void _initOnboarding() {
  sl
    // Data
    ..registerLazySingleton<OnboardingLocalDataSource>(
      () => OnboardingLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(sl()),
    )
    // Domain
    ..registerLazySingleton(() => GetOnboardingPagesUseCase(sl()))
    ..registerLazySingleton(() => CheckOnboardingCompletedUseCase(sl()))
    ..registerLazySingleton(() => CompleteOnboardingUseCase(sl()))
    // Presentation
    ..registerFactory(
      () => SplashCubit(
        checkOnboardingCompleted: sl(),
        getCurrentUser: sl(),
        checkSetupCompleted: sl(),
      ),
    )
    ..registerFactory(
      () => OnboardingCubit(getPages: sl(), completeOnboarding: sl()),
    );
}

void _initAuth() {
  sl
    // Data
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => ApiEndpoints.useFakeBackend
          ? FakeAuthRemoteDataSource()
          : AuthRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remoteDataSource: sl(), localDataSource: sl()),
    )
    // Domain
    ..registerLazySingleton(() => SignInUseCase(sl()))
    ..registerLazySingleton(() => SignUpUseCase(sl()))
    ..registerLazySingleton(() => SocialSignInUseCase(sl()))
    ..registerLazySingleton(() => GetCurrentUserUseCase(sl()))
    ..registerLazySingleton(() => SignOutUseCase(sl()))
    // Presentation
    ..registerFactory(
      () => SignInCubit(
        signIn: sl(),
        socialSignIn: sl(),
        checkSetupCompleted: sl(),
      ),
    )
    ..registerFactory(() => SignUpCubit(signUp: sl(), socialSignIn: sl()));
}

void _initSetup() {
  sl
    // Data
    ..registerLazySingleton<SetupLocalDataSource>(
      () => SetupLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<SetupRepository>(() => SetupRepositoryImpl(sl()))
    // Domain
    ..registerLazySingleton(() => GetSetupOptionsUseCase(sl()))
    ..registerLazySingleton(() => SaveStylePreferencesUseCase(sl()))
    ..registerLazySingleton(() => CheckSetupCompletedUseCase(sl()))
    ..registerLazySingleton(() => GetStylePreferencesUseCase(sl()))
    // Presentation
    ..registerFactory(
      () => SetupCubit(getOptions: sl(), savePreferences: sl()),
    );
}

void _initWardrobe() {
  sl
    // Data
    ..registerLazySingleton<WardrobeLocalDataSource>(
      () => WardrobeLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<ImageStorageDataSource>(
      ImageStorageDataSourceImpl.new,
    )
    // On-device stand-in until a vision-model backend exists.
    ..registerLazySingleton<ClothingAnalysisDataSource>(
      LocalClothingAnalysisDataSource.new,
    )
    ..registerLazySingleton<WardrobeRepository>(
      () => WardrobeRepositoryImpl(
        localDataSource: sl(),
        imageStorage: sl(),
        analysis: sl(),
      ),
    )
    // Domain
    ..registerLazySingleton(() => GetWardrobeItemsUseCase(sl()))
    ..registerLazySingleton(() => WatchWardrobeItemsUseCase(sl()))
    ..registerLazySingleton(() => GetClothingItemUseCase(sl()))
    ..registerLazySingleton(() => SaveClothingItemUseCase(sl()))
    ..registerLazySingleton(() => DeleteClothingItemUseCase(sl()))
    ..registerLazySingleton(() => ToggleFavoriteUseCase(sl()))
    ..registerLazySingleton(() => LoadSampleWardrobeUseCase(sl()))
    ..registerLazySingleton(() => StoreClothingImageUseCase(sl()))
    ..registerLazySingleton(() => AnalyzeClothingImageUseCase(sl()))
    // Presentation
    ..registerFactory(
      () => WardrobeCubit(
        watchItems: sl(),
        toggleFavorite: sl(),
        loadSampleWardrobe: sl(),
      ),
    )
    ..registerFactoryParam<ClothingDetailCubit, String, void>(
      (id, _) => ClothingDetailCubit(
        itemId: id,
        watchItems: sl(),
        toggleFavorite: sl(),
        saveItem: sl(),
        deleteItem: sl(),
      ),
    )
    ..registerFactoryParam<ItemFormCubit, ItemFormMode, void>(
      (mode, _) => ItemFormCubit(
        mode: mode,
        getItem: sl(),
        saveItem: sl(),
        storeImage: sl(),
      ),
    )
    ..registerFactory(
      () => AddItemCubit(storeImage: sl(), analyzeImage: sl(), saveItem: sl()),
    );
}

void _initHome() {
  sl
    // Data (sample weather and rule-based outfits until the APIs exist)
    ..registerLazySingleton<WeatherDataSource>(SampleWeatherDataSource.new)
    ..registerLazySingleton<OutfitEngineDataSource>(RuleBasedOutfitEngine.new)
    ..registerLazySingleton<HomeRepository>(
      () => HomeRepositoryImpl(weather: sl(), outfitEngine: sl()),
    )
    // Domain
    ..registerLazySingleton(() => GetWeatherUseCase(sl()))
    ..registerLazySingleton(() => SuggestOutfitUseCase(sl()))
    // Presentation
    ..registerFactory(
      () => HomeCubit(
        getCurrentUser: sl(),
        getStylePreferences: sl(),
        watchWardrobe: sl(),
        getWeather: sl(),
        suggestOutfit: sl(),
      ),
    );
}

void _initProfile() {
  sl.registerFactory(() => ProfileCubit(getCurrentUser: sl(), signOut: sl()));
}
