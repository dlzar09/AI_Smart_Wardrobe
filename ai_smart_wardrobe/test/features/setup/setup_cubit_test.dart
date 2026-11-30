import 'package:ai_smart_wardrobe/core/constants/storage_keys.dart';
import 'package:ai_smart_wardrobe/features/setup/data/datasources/setup_local_datasource.dart';
import 'package:ai_smart_wardrobe/features/setup/data/repositories/setup_repository_impl.dart';
import 'package:ai_smart_wardrobe/features/setup/domain/usecases/get_setup_options_usecase.dart';
import 'package:ai_smart_wardrobe/features/setup/domain/usecases/save_style_preferences_usecase.dart';
import 'package:ai_smart_wardrobe/features/setup/presentation/cubit/setup_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SetupCubit cubit;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    final repository = SetupRepositoryImpl(SetupLocalDataSourceImpl(prefs));
    cubit = SetupCubit(
      getOptions: GetSetupOptionsUseCase(repository),
      savePreferences: SaveStylePreferencesUseCase(repository),
    );
    await cubit.load();
  });

  tearDown(() => cubit.close());

  test('loads the six styles and twelve colors from the design', () {
    expect(cubit.state.options.styles, hasLength(6));
    expect(cubit.state.options.colors, hasLength(12));
  });

  test('allows at most three styles', () {
    for (final id in ['minimal', 'classic', 'romantic', 'edgy']) {
      cubit.toggleStyle(id);
    }
    expect(cubit.state.preferences.styleIds, ['minimal', 'classic', 'romantic']);
    cubit.toggleStyle('classic');
    expect(cubit.state.preferences.styleIds, ['minimal', 'romantic']);
  });

  test('manual city replaces device location', () {
    cubit
      ..allowDeviceLocation()
      ..setCity('  Paris ');
    expect(cubit.state.preferences.useDeviceLocation, isFalse);
    expect(cubit.state.preferences.city, 'Paris');
  });

  test('finish saves preferences and marks setup completed', () async {
    cubit.toggleFavoriteColor('camel');
    await cubit.finish();
    expect(cubit.state.status, SetupStatus.completed);
    expect(prefs.getBool(StorageKeys.setupCompleted), isTrue);
  });
}
