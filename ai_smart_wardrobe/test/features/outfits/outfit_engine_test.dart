import 'package:ai_smart_wardrobe/core/di/injection_container.dart';
import 'package:ai_smart_wardrobe/features/outfits/domain/entities/occasion.dart';
import 'package:ai_smart_wardrobe/features/outfits/domain/entities/outfit_entity.dart';
import 'package:ai_smart_wardrobe/features/outfits/domain/entities/outfit_failure.dart';
import 'package:ai_smart_wardrobe/features/outfits/domain/entities/outfit_request.dart';
import 'package:ai_smart_wardrobe/features/outfits/domain/usecases/build_outfit_usecase.dart';
import 'package:ai_smart_wardrobe/features/outfits/domain/usecases/get_alternatives_usecase.dart';
import 'package:ai_smart_wardrobe/features/outfits/domain/usecases/prepare_outfit_request_usecase.dart';
import 'package:ai_smart_wardrobe/features/profile/domain/entities/profile_settings_entity.dart';
import 'package:ai_smart_wardrobe/features/profile/domain/usecases/save_weather_settings_usecase.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/entities/clothing_item_entity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  Future<OutfitRequest> request(Occasion occasion, {bool evening = false}) async =>
      (await sl<PrepareOutfitRequestUseCase>()(
        PrepareOutfitParams(occasion: occasion, evening: evening),
      ))
          .getOrElse(() => throw StateError('prepare failed'));

  bool complete(OutfitEntity o) {
    final cats = o.items.map((i) => i.category).toSet();
    final dress = cats.contains(ClothingCategory.dresses);
    final top = cats.contains(ClothingCategory.tops) ||
        cats.contains(ClothingCategory.knitwear);
    final separates = top && cats.contains(ClothingCategory.bottoms);
    return (dress || separates) && cats.contains(ClothingCategory.shoes);
  }

  setUp(() => startTestApp(sampleWardrobe: true));

  test('every occasion gets a complete, explained, scored outfit', () async {
    for (final occasion in Occasion.values) {
      final result = await sl<BuildOutfitUseCase>()(await request(occasion));
      final outfit = result.getOrElse(() => throw StateError('$occasion failed'));
      expect(complete(outfit), isTrue, reason: '$occasion: ${outfit.items}');
      expect(outfit.score, inInclusiveRange(0, 100));
      expect(outfit.explanation, isNotEmpty);
      expect(outfit.breakdown.map((b) => b.label), contains('Weather'));
    }
  });

  test('alternatives are different looks for the same request', () async {
    final r = await request(Occasion.dateNight, evening: true);
    final best = sl<BuildOutfitUseCase>();
    final first = (await best(r)).getOrElse(() => throw StateError(''));
    final alternatives = sl<GetAlternativesUseCase>()(r);
    expect(alternatives, isNotEmpty);
    for (final a in alternatives) {
      expect(a.items.map((i) => i.id).toSet(),
          isNot(equals(first.items.map((i) => i.id).toSet())));
    }
  });

  test('a wardrobe without bottoms or dresses is reported as incomplete',
      () async {
    final r = await request(Occasion.casualOuting);
    final tops = r.wardrobe
        .where((i) =>
            i.category != ClothingCategory.bottoms &&
            i.category != ClothingCategory.dresses)
        .toList();
    final result = await sl<BuildOutfitUseCase>()(
      OutfitRequest(occasion: r.occasion, weather: r.weather, wardrobe: tops),
    );
    expect(result.isLeft(), isTrue);
    result.fold((f) => expect(f, isA<IncompleteOutfitFailure>()), (_) {});
  });

  test('"runs cold" lowers the temperature outfits are built for', () async {
    final neutral = await request(Occasion.everyday);
    await sl<SaveWeatherSettingsUseCase>()(
      const WeatherSettingsEntity(feel: TemperatureFeel.runsCold),
    );
    final cold = await request(Occasion.everyday);
    expect(cold.feltTemperature, lessThan(neutral.feltTemperature));
  });
}
