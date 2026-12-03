import 'package:equatable/equatable.dart';

import 'clothing_item_entity.dart';

enum WardrobeSort {
  mostWorn('Most worn'),
  newest('Newest'),
  leastWorn('Least worn');

  const WardrobeSort(this.label);

  final String label;
}

/// Search text, category tab and the Filters sheet, applied together.
class WardrobeFilter extends Equatable {
  const WardrobeFilter({
    this.query = '',
    this.category,
    this.categories = const {},
    this.colors = const {},
    this.seasons = const {},
    this.sort = WardrobeSort.mostWorn,
  });

  final String query;

  /// Selected category tab; `null` = "All".
  final ClothingCategory? category;

  /// Categories ticked in the Filters sheet.
  final Set<ClothingCategory> categories;
  final Set<String> colors;
  final Set<Season> seasons;
  final WardrobeSort sort;

  /// Number of sheet filters in use (badge on the filter button).
  int get activeCount =>
      categories.length + colors.length + seasons.length;

  bool get isSearching => query.trim().isNotEmpty || activeCount > 0;

  List<ClothingItemEntity> apply(List<ClothingItemEntity> items) {
    final q = query.trim().toLowerCase();
    final result = items.where((item) {
      if (category != null && item.category != category) return false;
      if (categories.isNotEmpty && !categories.contains(item.category)) {
        return false;
      }
      if (colors.isNotEmpty && !colors.contains(item.colorName)) return false;
      if (seasons.isNotEmpty && !item.seasons.any(seasons.contains)) {
        return false;
      }
      if (q.isEmpty) return true;
      return [
        item.name,
        item.category.label,
        item.subcategory,
        item.colorName,
        item.fabric,
        item.brand,
      ].whereType<String>().any((field) => field.toLowerCase().contains(q));
    }).toList();

    switch (sort) {
      case WardrobeSort.mostWorn:
        result.sort((a, b) => b.timesWorn.compareTo(a.timesWorn));
      case WardrobeSort.leastWorn:
        result.sort((a, b) => a.timesWorn.compareTo(b.timesWorn));
      case WardrobeSort.newest:
        result.sort((a, b) => b.addedAt.compareTo(a.addedAt));
    }
    return result;
  }

  WardrobeFilter copyWith({
    String? query,
    ClothingCategory? Function()? category,
    Set<ClothingCategory>? categories,
    Set<String>? colors,
    Set<Season>? seasons,
    WardrobeSort? sort,
  }) =>
      WardrobeFilter(
        query: query ?? this.query,
        category: category != null ? category() : this.category,
        categories: categories ?? this.categories,
        colors: colors ?? this.colors,
        seasons: seasons ?? this.seasons,
        sort: sort ?? this.sort,
      );

  @override
  List<Object?> get props => [query, category, categories, colors, seasons, sort];
}
