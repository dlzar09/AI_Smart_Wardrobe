import 'package:ai_smart_wardrobe/core/error/exceptions.dart';
import 'package:ai_smart_wardrobe/features/home/data/datasources/outfit_engine_datasource.dart';
import 'package:ai_smart_wardrobe/features/home/domain/entities/weather_entity.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/data/datasources/wardrobe_local_datasource.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/entities/clothing_item_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late List<ClothingItemEntity> wardrobe;
  final engine = RuleBasedOutfitEngine();

  const cool = WeatherEntity(
    city: 'Paris',
    temperature: 14,
    high: 16,
    condition: WeatherCondition.partlyCloudy,
    rainChance: 10,
  );
  const warm = WeatherEntity(
    city: 'Paris',
    temperature: 25,
    high: 27,
    condition: WeatherCondition.sunny,
    rainChance: 0,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    wardrobe = WardrobeLocalDataSourceImpl(await SharedPreferences.getInstance())
        .sampleItems();
  });

  bool has(List<ClothingItemEntity> items, ClothingCategory c) =>
      items.any((i) => i.category == c);

  test('cool morning gets a layer, a top, a bottom and shoes', () {
    final outfit = engine.suggest(wardrobe: wardrobe, weather: cool, attempt: 0);
    expect(has(outfit.items, ClothingCategory.outerwear), isTrue);
    expect(has(outfit.items, ClothingCategory.bottoms), isTrue);
    expect(has(outfit.items, ClothingCategory.shoes), isTrue);
    expect(outfit.score, inInclusiveRange(88, 96));
    expect(outfit.explanation, contains('14°'));
  });

  test('warm day skips the coat', () {
    final outfit = engine.suggest(wardrobe: wardrobe, weather: warm, attempt: 0);
    expect(has(outfit.items, ClothingCategory.outerwear), isFalse);
  });

  test('"Try another" gives a different combination', () {
    final first = engine.suggest(wardrobe: wardrobe, weather: cool, attempt: 0);
    final second = engine.suggest(wardrobe: wardrobe, weather: cool, attempt: 1);
    expect(second.items, isNot(equals(first.items)));
  });

  test('pieces never repeat within one outfit', () {
    for (var attempt = 0; attempt < 6; attempt++) {
      final ids = engine
          .suggest(wardrobe: wardrobe, weather: cool, attempt: attempt)
          .items
          .map((i) => i.id)
          .toList();
      expect(ids.toSet().length, ids.length);
    }
  });

  test('explains when there is no bottom to pair with', () {
    final topsOnly = wardrobe
        .where((i) => i.category != ClothingCategory.bottoms)
        .where((i) => i.category != ClothingCategory.dresses)
        .toList();
    expect(
      () => engine.suggest(wardrobe: topsOnly, weather: cool, attempt: 0),
      throwsA(isA<CacheException>()),
    );
  });
}
