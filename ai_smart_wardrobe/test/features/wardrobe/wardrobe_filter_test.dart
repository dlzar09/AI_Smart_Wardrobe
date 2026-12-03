import 'package:ai_smart_wardrobe/features/wardrobe/domain/entities/clothing_item_entity.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/entities/wardrobe_filter.dart';
import 'package:flutter_test/flutter_test.dart';

ClothingItemEntity _item(
  String id,
  ClothingCategory category, {
  String color = 'Black',
  int worn = 0,
  List<Season> seasons = const [],
  int addedDaysAgo = 0,
}) =>
    ClothingItemEntity(
      id: id,
      name: '$color ${category.label} $id',
      category: category,
      imagePath: 'assets/x.png',
      addedAt: DateTime(2026, 1, 30).subtract(Duration(days: addedDaysAgo)),
      colorName: color,
      timesWorn: worn,
      seasons: seasons,
    );

void main() {
  final items = [
    _item('1', ClothingCategory.tops, color: 'White', worn: 3),
    _item('2', ClothingCategory.bottoms, worn: 10, seasons: [Season.winter]),
    _item('3', ClothingCategory.shoes, worn: 1, addedDaysAgo: 30),
    _item('4', ClothingCategory.tops, color: 'Camel', worn: 7,
        seasons: [Season.autumn]),
  ];

  test('category tab narrows the list', () {
    final result =
        const WardrobeFilter(category: ClothingCategory.tops).apply(items);
    expect(result.map((i) => i.id), ['4', '1']);
  });

  test('search matches name, color and category, case-insensitive', () {
    expect(const WardrobeFilter(query: 'black').apply(items), hasLength(2));
    expect(const WardrobeFilter(query: 'SHOES').apply(items), hasLength(1));
  });

  test('sheet filters combine with AND across groups', () {
    const filter = WardrobeFilter(
      colors: {'Black'},
      seasons: {Season.winter},
    );
    expect(filter.apply(items).map((i) => i.id), ['2']);
    expect(filter.activeCount, 2);
  });

  test('sorting', () {
    expect(
      const WardrobeFilter(sort: WardrobeSort.leastWorn)
          .apply(items)
          .first
          .id,
      '3',
    );
    expect(
      const WardrobeFilter(sort: WardrobeSort.newest).apply(items).last.id,
      '3',
    );
  });
}
