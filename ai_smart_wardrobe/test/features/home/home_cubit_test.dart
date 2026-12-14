import 'package:ai_smart_wardrobe/core/di/injection_container.dart';
import 'package:ai_smart_wardrobe/core/usecases/usecase.dart';
import 'package:ai_smart_wardrobe/features/favorites/domain/entities/saved_outfit_entity.dart';
import 'package:ai_smart_wardrobe/features/favorites/domain/usecases/watch_outfit_history_usecase.dart';
import 'package:ai_smart_wardrobe/features/home/presentation/cubit/home_cubit.dart';
import 'package:ai_smart_wardrobe/features/outfits/domain/entities/occasion.dart';
import 'package:ai_smart_wardrobe/features/planner/domain/entities/event_entity.dart';
import 'package:ai_smart_wardrobe/features/planner/domain/usecases/save_event_usecase.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/usecases/load_sample_wardrobe_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  late HomeCubit cubit;

  Future<HomeCubit> makeCubit() async {
    final c = HomeCubit(
      getCurrentUser: sl(),
      getStylePreferences: sl(),
      getWeatherSettings: sl(),
      watchWardrobe: sl(),
      watchEvents: sl(),
      getWeather: sl(),
      prepareOutfit: sl(),
      buildOutfit: sl(),
      recordSuggestion: sl(),
      restyleStepDuration: Duration.zero,
    );
    await c.load();
    await settle();
    return c;
  }

  tearDown(() => cubit.close());

  test('empty wardrobe shows first run with setup choices and city', () async {
    await startTestApp();
    cubit = await makeCubit();
    expect(cubit.state.status, HomeStatus.firstRun);
    expect(cubit.state.styleNames, ['Minimal', 'Classic']);
    expect(cubit.state.weather?.city, 'Lyon');
    expect(cubit.state.piecesMissing, 5);
  });

  test('adding the sample wardrobe unlocks today\'s outfit and logs it',
      () async {
    await startTestApp();
    cubit = await makeCubit();
    await sl<LoadSampleWardrobeUseCase>()(const NoParams());
    await settle();
    expect(cubit.state.status, HomeStatus.ready);
    expect(cubit.state.outfit?.occasion, Occasion.everyday);
    final history = await sl<WatchOutfitHistoryUseCase>()().first;
    expect(history.single.status, HistoryStatus.suggested);
    expect(history.single.outfit.id, cubit.state.outfit!.id);
  });

  test('try another goes through restyling to a new suggestion', () async {
    await startTestApp(sampleWardrobe: true);
    cubit = await makeCubit();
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

  test('a planned event later today dresses Home for it', () async {
    await startTestApp(sampleWardrobe: true);
    final now = DateTime.now();
    final start = now.add(const Duration(hours: 1));
    await sl<SaveEventUseCase>()(
      EventEntity(
        id: '',
        name: 'Client pitch',
        occasion: Occasion.businessMeeting,
        start: start,
        end: start.add(const Duration(hours: 1)),
      ),
    );
    cubit = await makeCubit();
    if (!DateUtils.isSameDay(start, now)) return; // ran just before midnight
    expect(cubit.state.upcoming, hasLength(1));
    expect(cubit.state.outfit?.occasion, Occasion.businessMeeting);
    expect(cubit.state.outfit?.context, startsWith('Client pitch'));
  });
}

abstract final class DateUtils {
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
