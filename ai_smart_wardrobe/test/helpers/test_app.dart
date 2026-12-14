import 'package:ai_smart_wardrobe/core/di/injection_container.dart';
import 'package:ai_smart_wardrobe/core/usecases/usecase.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/usecases/load_sample_wardrobe_usecase.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fresh dependency graph over in-memory SharedPreferences — the same wiring
/// the app uses, so tests also cover the DI registrations.
Future<void> startTestApp({
  Map<String, Object> prefs = const {},
  bool sampleWardrobe = false,
}) async {
  await sl.reset();
  SharedPreferences.setMockInitialValues({
    'style_preferences': '{"style_ids":["minimal","classic"],"city":"Lyon"}',
    ...prefs,
  });
  await initDependencies();
  if (sampleWardrobe) await sl<LoadSampleWardrobeUseCase>()(const NoParams());
}

/// Lets stream listeners and microtasks run.
Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));
