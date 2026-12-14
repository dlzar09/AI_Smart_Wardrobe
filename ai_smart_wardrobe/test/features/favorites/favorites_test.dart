import 'package:ai_smart_wardrobe/core/di/injection_container.dart';
import 'package:ai_smart_wardrobe/features/favorites/domain/entities/saved_outfit_entity.dart';
import 'package:ai_smart_wardrobe/features/favorites/domain/usecases/record_suggestion_usecase.dart';
import 'package:ai_smart_wardrobe/features/favorites/domain/usecases/save_outfit_usecase.dart';
import 'package:ai_smart_wardrobe/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:ai_smart_wardrobe/features/outfits/domain/entities/occasion.dart';
import 'package:ai_smart_wardrobe/features/outfits/domain/entities/outfit_entity.dart';
import 'package:ai_smart_wardrobe/features/outfits/domain/usecases/build_outfit_usecase.dart';
import 'package:ai_smart_wardrobe/features/outfits/domain/usecases/prepare_outfit_request_usecase.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/repositories/wardrobe_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  late FavoritesCubit cubit;

  Future<OutfitEntity> outfitFor(Occasion occasion) async {
    final r = (await sl<PrepareOutfitRequestUseCase>()(
      PrepareOutfitParams(occasion: occasion),
    ))
        .getOrElse(() => throw StateError(''));
    return (await sl<BuildOutfitUseCase>()(r)).getOrElse(() => throw StateError(''));
  }

  setUp(() async {
    await startTestApp(sampleWardrobe: true);
    cubit = sl<FavoritesCubit>(param1: LibraryTab.saved)..load();
    await settle();
  });

  tearDown(() => cubit.close());

  test('saved outfits appear, filter by occasion and can be removed', () async {
    final date = await outfitFor(Occasion.dateNight);
    final work = await outfitFor(Occasion.businessMeeting);
    await sl<SaveOutfitUseCase>()(date);
    await sl<SaveOutfitUseCase>()(work);
    await settle();
    expect(cubit.state.saved, hasLength(2));
    expect(cubit.state.filters,
        containsAll([SavedFilter.all, SavedFilter.dateNight, SavedFilter.work]));

    cubit.setFilter(SavedFilter.work);
    expect(cubit.state.visibleSaved.single.outfit.id, work.id);

    await cubit.remove(work);
    await settle();
    expect(cubit.state.saved.single.outfit.id, date.id);
  });

  test('wear today logs history, counts wears and updates the pieces',
      () async {
    final outfit = await outfitFor(Occasion.casualOuting);
    await sl<SaveOutfitUseCase>()(outfit);
    await sl<RecordSuggestionUseCase>()(
      OutfitLogParams(outfit: outfit, context: 'Everyday'),
    );
    await settle();
    expect(cubit.state.history.single.status, HistoryStatus.suggested);

    final before = {for (final i in outfit.items) i.id: i.timesWorn};
    await cubit.wearToday(outfit);
    await settle();

    expect(cubit.state.history.single.status, HistoryStatus.worn);
    expect(cubit.state.saved.single.timesWorn, 1);
    expect(cubit.state.worn.single.$2, 1);
    expect(cubit.state.monthStats.outfits, 1);
    final items = (await sl<WardrobeRepository>().getItems()).getOrElse(() => []);
    for (final i in items.where((i) => before.containsKey(i.id))) {
      expect(i.timesWorn, before[i.id]! + 1);
      expect(i.lastWorn, isNotNull);
    }
  });
}
