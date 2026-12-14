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
import '../../features/auth/domain/usecases/delete_account_usecase.dart';
import '../../features/auth/domain/usecases/update_profile_usecase.dart';
import '../../features/favorites/data/datasources/favorites_local_datasource.dart';
import '../../features/favorites/data/repositories/favorites_repository_impl.dart';
import '../../features/favorites/domain/repositories/favorites_repository.dart';
import '../../features/favorites/domain/usecases/mark_outfit_worn_usecase.dart';
import '../../features/favorites/domain/usecases/record_suggestion_usecase.dart';
import '../../features/favorites/domain/usecases/remove_saved_outfit_usecase.dart';
import '../../features/favorites/domain/usecases/save_outfit_usecase.dart';
import '../../features/favorites/domain/usecases/watch_outfit_history_usecase.dart';
import '../../features/favorites/domain/usecases/watch_saved_outfits_usecase.dart';
import '../../features/favorites/presentation/cubit/favorites_cubit.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/outfits/data/datasources/outfit_engine.dart';
import '../../features/outfits/data/repositories/outfit_repository_impl.dart';
import '../../features/outfits/domain/repositories/outfit_repository.dart';
import '../../features/outfits/domain/usecases/build_outfit_usecase.dart';
import '../../features/outfits/domain/usecases/get_alternatives_usecase.dart';
import '../../features/outfits/domain/usecases/prepare_outfit_request_usecase.dart';
import '../../features/outfits/domain/usecases/rank_additions_usecase.dart';
import '../../features/outfits/domain/usecases/rank_replacements_usecase.dart';
import '../../features/outfits/domain/usecases/rescore_outfit_usecase.dart';
import '../../features/planner/data/datasources/planner_local_datasource.dart';
import '../../features/planner/data/repositories/planner_repository_impl.dart';
import '../../features/planner/domain/repositories/planner_repository.dart';
import '../../features/planner/domain/usecases/delete_event_usecase.dart';
import '../../features/planner/domain/usecases/plan_outfit_usecase.dart';
import '../../features/planner/domain/usecases/save_event_usecase.dart';
import '../../features/planner/domain/usecases/watch_events_usecase.dart';
import '../../features/planner/presentation/cubit/create_event_cubit.dart';
import '../../features/planner/presentation/cubit/event_detail_cubit.dart';
import '../../features/planner/presentation/cubit/planner_cubit.dart';
import '../../features/profile/data/datasources/profile_settings_local_datasource.dart';
import '../../features/profile/data/repositories/profile_settings_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_settings_repository.dart';
import '../../features/profile/domain/usecases/export_user_data_usecase.dart';
import '../../features/profile/domain/usecases/get_notification_settings_usecase.dart';
import '../../features/profile/domain/usecases/get_weather_settings_usecase.dart';
import '../../features/profile/domain/usecases/save_notification_settings_usecase.dart';
import '../../features/profile/domain/usecases/save_weather_settings_usecase.dart';
import '../../features/profile/presentation/cubit/account_cubit.dart';
import '../../features/profile/presentation/cubit/profile_cubit.dart';
import '../../features/profile/presentation/cubit/settings_cubits.dart';
import '../../features/recommendations/presentation/cubit/recommendation_cubit.dart';
import '../../features/stylist/data/datasources/stylist_engine.dart';
import '../../features/stylist/data/datasources/stylist_local_datasource.dart';
import '../../features/stylist/data/repositories/stylist_repository_impl.dart';
import '../../features/stylist/domain/repositories/stylist_repository.dart';
import '../../features/stylist/domain/usecases/send_message_usecase.dart';
import '../../features/stylist/domain/usecases/watch_conversations_usecase.dart';
import '../../features/stylist/presentation/cubit/stylist_cubit.dart';
import '../../features/weather/data/datasources/weather_datasource.dart';
import '../../features/weather/data/repositories/weather_repository_impl.dart';
import '../../features/weather/domain/repositories/weather_repository.dart';
import '../../features/weather/domain/usecases/get_weather_usecase.dart';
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
  _initWeather();
  _initProfileSettings();
  _initOutfits();
  _initFavorites();
  _initPlanner();
  _initHome();
  _initRecommendations();
  _initStylist();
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
    ..registerLazySingleton(() => UpdateProfileUseCase(sl()))
    ..registerLazySingleton(() => DeleteAccountUseCase(sl()))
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

void _initWeather() {
  sl
    // Sample forecast until a weather API is connected.
    ..registerLazySingleton<WeatherDataSource>(SampleWeatherDataSource.new)
    ..registerLazySingleton<WeatherRepository>(
      () => WeatherRepositoryImpl(weather: sl(), preferences: sl()),
    )
    ..registerLazySingleton(() => GetWeatherUseCase(sl()));
}

void _initProfileSettings() {
  sl
    ..registerLazySingleton<ProfileSettingsLocalDataSource>(
      () => ProfileSettingsLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<ProfileSettingsRepository>(
      () => ProfileSettingsRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetNotificationSettingsUseCase(sl()))
    ..registerLazySingleton(() => SaveNotificationSettingsUseCase(sl()))
    ..registerLazySingleton(() => GetWeatherSettingsUseCase(sl()))
    ..registerLazySingleton(() => SaveWeatherSettingsUseCase(sl()))
    ..registerLazySingleton(() => ExportUserDataUseCase(sl()));
}

void _initOutfits() {
  sl
    // Rule-based stylist until a model backend exists.
    ..registerLazySingleton(OutfitEngine.new)
    ..registerLazySingleton<OutfitRepository>(
      () => OutfitRepositoryImpl(
        engine: sl(),
        wardrobe: sl(),
        weather: sl(),
        preferences: sl(),
        settings: sl(),
      ),
    )
    ..registerLazySingleton(() => PrepareOutfitRequestUseCase(sl()))
    ..registerLazySingleton(() => BuildOutfitUseCase(sl()))
    ..registerLazySingleton(() => GetAlternativesUseCase(sl()))
    ..registerLazySingleton(() => RankReplacementsUseCase(sl()))
    ..registerLazySingleton(() => RankAdditionsUseCase(sl()))
    ..registerLazySingleton(() => RescoreOutfitUseCase(sl()));
}

void _initFavorites() {
  sl
    ..registerLazySingleton<FavoritesLocalDataSource>(
      () => FavoritesLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<FavoritesRepository>(
      () => FavoritesRepositoryImpl(local: sl(), wardrobe: sl()),
    )
    ..registerLazySingleton(() => WatchSavedOutfitsUseCase(sl()))
    ..registerLazySingleton(() => WatchOutfitHistoryUseCase(sl()))
    ..registerLazySingleton(() => SaveOutfitUseCase(sl()))
    ..registerLazySingleton(() => RemoveSavedOutfitUseCase(sl()))
    ..registerLazySingleton(() => RecordSuggestionUseCase(sl()))
    ..registerLazySingleton(() => MarkOutfitWornUseCase(sl()))
    ..registerFactoryParam<FavoritesCubit, LibraryTab, void>(
      (tab, _) => FavoritesCubit(
        watchSaved: sl(),
        watchHistory: sl(),
        watchWardrobe: sl(),
        removeSaved: sl(),
        markWorn: sl(),
        initialTab: tab,
      ),
    );
}

void _initPlanner() {
  sl
    ..registerLazySingleton<PlannerLocalDataSource>(
      () => PlannerLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<PlannerRepository>(
      () => PlannerRepositoryImpl(local: sl(), wardrobe: sl()),
    )
    ..registerLazySingleton(() => WatchEventsUseCase(sl()))
    ..registerLazySingleton(() => SaveEventUseCase(sl()))
    ..registerLazySingleton(() => DeleteEventUseCase(sl()))
    ..registerLazySingleton(() => PlanOutfitUseCase(sl()))
    ..registerFactory(() => PlannerCubit(watchEvents: sl(), planOutfit: sl()))
    ..registerFactoryParam<CreateEventCubit, DateTime?, void>(
      (date, _) => CreateEventCubit(saveEvent: sl(), date: date),
    )
    ..registerFactoryParam<EventDetailCubit, String, void>(
      (id, _) => EventDetailCubit(
        eventId: id,
        watchEvents: sl(),
        prepareRequest: sl(),
        buildOutfit: sl(),
        getAlternatives: sl(),
        rankReplacements: sl(),
        rankAdditions: sl(),
        rescore: sl(),
        planOutfit: sl(),
        deleteEvent: sl(),
      ),
    );
}

void _initHome() {
  sl.registerFactory(
    () => HomeCubit(
      getCurrentUser: sl(),
      getStylePreferences: sl(),
      getWeatherSettings: sl(),
      watchWardrobe: sl(),
      watchEvents: sl(),
      getWeather: sl(),
      prepareOutfit: sl(),
      buildOutfit: sl(),
      recordSuggestion: sl(),
    ),
  );
}

void _initRecommendations() {
  sl.registerFactory(
    () => RecommendationCubit(
      prepareRequest: sl(),
      buildOutfit: sl(),
      getAlternatives: sl(),
      rankReplacements: sl(),
      rankAdditions: sl(),
      rescore: sl(),
      saveOutfit: sl(),
      getWeather: sl(),
    ),
  );
}

void _initStylist() {
  sl
    ..registerLazySingleton(
      () => StylistEngine(outfits: sl(), favorites: sl()),
    )
    ..registerLazySingleton<StylistLocalDataSource>(
      () => StylistLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<StylistRepository>(
      () => StylistRepositoryImpl(local: sl(), engine: sl(), wardrobe: sl()),
    )
    ..registerLazySingleton(() => SendMessageUseCase(sl()))
    ..registerLazySingleton(() => WatchConversationsUseCase(sl()))
    ..registerFactory(
      () => StylistCubit(
        sendMessage: sl(),
        watchConversations: sl(),
        getWeather: sl(),
        watchWardrobe: sl(),
        watchEvents: sl(),
        getCurrentUser: sl(),
      ),
    );
}

void _initProfile() {
  sl
    ..registerFactory(
      () => ProfileCubit(
        getCurrentUser: sl(),
        signOut: sl(),
        getStylePreferences: sl(),
        watchWardrobe: sl(),
        watchSaved: sl(),
        watchHistory: sl(),
        watchEvents: sl(),
      ),
    )
    ..registerFactory(
      () => StylePreferencesCubit(
        getPreferences: sl(),
        getOptions: sl(),
        savePreferences: sl(),
      ),
    )
    ..registerFactory(
      () => NotificationsCubit(getSettings: sl(), saveSettings: sl()),
    )
    ..registerFactory(
      () => WeatherLocationCubit(
        getSettings: sl(),
        saveSettings: sl(),
        getPreferences: sl(),
        savePreferences: sl(),
        getWeather: sl(),
      ),
    )
    ..registerFactory(
      () => AccountCubit(
        getCurrentUser: sl(),
        updateProfile: sl(),
        deleteAccount: sl(),
        exportData: sl(),
        storeImage: sl(),
      ),
    );
}
