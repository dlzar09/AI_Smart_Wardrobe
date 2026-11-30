import 'package:ai_smart_wardrobe/core/constants/storage_keys.dart';
import 'package:ai_smart_wardrobe/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:ai_smart_wardrobe/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:ai_smart_wardrobe/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:ai_smart_wardrobe/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:ai_smart_wardrobe/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:ai_smart_wardrobe/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:ai_smart_wardrobe/features/onboarding/domain/usecases/check_onboarding_completed_usecase.dart';
import 'package:ai_smart_wardrobe/features/onboarding/presentation/cubit/splash_cubit.dart';
import 'package:ai_smart_wardrobe/features/setup/data/datasources/setup_local_datasource.dart';
import 'package:ai_smart_wardrobe/features/setup/data/repositories/setup_repository_impl.dart';
import 'package:ai_smart_wardrobe/features/setup/domain/usecases/check_setup_completed_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SplashDestination?> _destinationFor(Map<String, Object> stored) async {
  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  final cubit = SplashCubit(
    checkOnboardingCompleted: CheckOnboardingCompletedUseCase(
      OnboardingRepositoryImpl(OnboardingLocalDataSourceImpl(prefs)),
    ),
    getCurrentUser: GetCurrentUserUseCase(
      AuthRepositoryImpl(
        remoteDataSource: FakeAuthRemoteDataSource(),
        localDataSource: AuthLocalDataSourceImpl(prefs),
      ),
    ),
    checkSetupCompleted: CheckSetupCompletedUseCase(
      SetupRepositoryImpl(SetupLocalDataSourceImpl(prefs)),
    ),
    minimumDuration: Duration.zero,
  );
  await cubit.start();
  final destination = cubit.state.destination;
  await cubit.close();
  return destination;
}

void main() {
  const user = '{"id":"1","full_name":"Sara Karim",'
      '"email":"sara@hey.com","provider":"email"}';

  test('first launch goes to onboarding', () async {
    expect(await _destinationFor({}), SplashDestination.onboarding);
  });

  test('returning visitor goes to welcome', () async {
    expect(
      await _destinationFor({StorageKeys.onboardingCompleted: true}),
      SplashDestination.welcome,
    );
  });

  test('signed-in user without setup goes to setup', () async {
    expect(
      await _destinationFor({StorageKeys.cachedUser: user}),
      SplashDestination.setup,
    );
  });

  test('signed-in user with setup goes home', () async {
    expect(
      await _destinationFor({
        StorageKeys.cachedUser: user,
        StorageKeys.setupCompleted: true,
      }),
      SplashDestination.home,
    );
  });
}
