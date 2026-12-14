import 'package:ai_smart_wardrobe/core/di/injection_container.dart';
import 'package:ai_smart_wardrobe/core/usecases/usecase.dart';
import 'package:ai_smart_wardrobe/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:ai_smart_wardrobe/features/auth/domain/usecases/sign_up_usecase.dart';
import 'package:ai_smart_wardrobe/features/weather/domain/entities/weather_entity.dart';
import 'package:ai_smart_wardrobe/features/profile/domain/usecases/export_user_data_usecase.dart';
import 'package:ai_smart_wardrobe/features/profile/presentation/cubit/account_cubit.dart';
import 'package:ai_smart_wardrobe/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:ai_smart_wardrobe/features/profile/presentation/cubit/settings_cubits.dart';
import 'package:ai_smart_wardrobe/features/setup/domain/entities/style_preferences_entity.dart';
import 'package:ai_smart_wardrobe/features/setup/domain/usecases/get_style_preferences_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  setUp(() async {
    await startTestApp(sampleWardrobe: true);
    await sl<SignUpUseCase>()(
      const SignUpParams(
        fullName: 'Ava Laurent',
        email: 'ava@example.com',
        password: 'password123',
      ),
    );
  });

  test('profile shows the account, counts and a style DNA', () async {
    final cubit = sl<ProfileCubit>();
    await cubit.load();
    await settle();
    expect(cubit.state.user?.initials, 'AL');
    expect(cubit.state.styleNames, ['Minimal', 'Classic']);
    expect(cubit.state.pieces, greaterThan(5));
    expect(cubit.state.dnaColors, isNotEmpty);
    await cubit.close();
  });

  test('account validates, saves, and exports without the token', () async {
    final cubit = sl<AccountCubit>();
    await cubit.load();
    cubit.emailChanged('not-an-email');
    await cubit.save();
    expect(cubit.state.emailError, isNotNull);
    expect(cubit.state.status, AccountStatus.editing);

    cubit
      ..emailChanged('ava.l@example.com')
      ..nameChanged('Ava L. Laurent')
      ..phoneChanged('+33 6 12 34 56 78');
    await cubit.save();
    expect(cubit.state.status, AccountStatus.saved);
    final user = (await sl<GetCurrentUserUseCase>()(const NoParams()))
        .getOrElse(() => null);
    expect(user?.email, 'ava.l@example.com');
    expect(user?.phone, '+33 6 12 34 56 78');

    final json = (await sl<ExportUserDataUseCase>()(const NoParams()))
        .getOrElse(() => '');
    expect(json, contains('ava.l@example.com'));
    expect(json, isNot(contains('access_token')));

    await cubit.deleteAccount();
    expect(cubit.state.status, AccountStatus.deleted);
    expect(
      (await sl<GetCurrentUserUseCase>()(const NoParams())).getOrElse(() => null),
      isNull,
    );
    await cubit.close();
  });

  test('style preferences save fit and comfort choices', () async {
    final cubit = sl<StylePreferencesCubit>();
    await cubit.load();
    cubit
      ..toggleStyle('streetwear')
      ..setFit(PreferredFit.tailored)
      ..setFlatShoes(true);
    await cubit.save();
    expect(cubit.state.saved, isTrue);
    final prefs = (await sl<GetStylePreferencesUseCase>()(const NoParams()))
        .getOrElse(() => const StylePreferencesEntity());
    expect(prefs.styleIds, contains('streetwear'));
    expect(prefs.fit, PreferredFit.tailored);
    expect(prefs.flatShoesOnWeekdays, isTrue);
    await cubit.close();
  });

  test('weather settings and city persist', () async {
    final cubit = sl<WeatherLocationCubit>();
    await cubit.load();
    expect(cubit.state.weather?.city, 'Lyon');
    await cubit.updateSettings(
      cubit.state.settings.copyWith(unit: TemperatureUnit.fahrenheit),
    );
    await cubit.setCity('Berlin');
    await cubit.close();

    final again = sl<WeatherLocationCubit>();
    await again.load();
    expect(again.state.settings.unit, TemperatureUnit.fahrenheit);
    expect(again.state.weather?.city, 'Berlin');
    await again.close();
  });

  test('notification changes are kept', () async {
    final cubit = sl<NotificationsCubit>();
    await cubit.load();
    await cubit.update(cubit.state!.copyWith(productNews: true, dailyTime: 8 * 60));
    await cubit.close();
    final again = sl<NotificationsCubit>();
    await again.load();
    expect(again.state!.productNews, isTrue);
    expect(again.state!.dailyTime, 480);
    await again.close();
  });
}
