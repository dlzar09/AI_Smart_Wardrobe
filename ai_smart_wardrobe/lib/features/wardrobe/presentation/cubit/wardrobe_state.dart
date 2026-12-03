part of 'wardrobe_cubit.dart';

enum WardrobeStatus { loading, ready, failure }

class WardrobeState extends Equatable {
  const WardrobeState({
    this.status = WardrobeStatus.loading,
    this.items = const [],
    this.filter = const WardrobeFilter(),
    this.searchOpen = false,
    this.message,
  });

  final WardrobeStatus status;
  final List<ClothingItemEntity> items;
  final WardrobeFilter filter;

  /// Search results layout (back arrow, active filter chips, result count).
  final bool searchOpen;
  final String? message;

  List<ClothingItemEntity> get visibleItems => filter.apply(items);

  bool get isEmpty => status == WardrobeStatus.ready && items.isEmpty;

  /// Categories that have at least one item, for the tabs.
  List<ClothingCategory> get categoriesInUse => [
        for (final c in ClothingCategory.values)
          if (items.any((i) => i.category == c)) c,
      ];

  int countFor(ClothingCategory? category) => category == null
      ? items.length
      : items.where((i) => i.category == category).length;

  /// Colors present in the wardrobe, for the Filters sheet.
  List<String> get colorsInUse =>
      items.map((i) => i.colorName).whereType<String>().toSet().toList();

  /// Pieces not worn in 60+ days (the "haven't been worn" nudge).
  List<ClothingItemEntity> get forgotten {
    final now = DateTime.now();
    return items
        .where((i) =>
            i.lastWorn == null || now.difference(i.lastWorn!).inDays >= 60)
        .toList();
  }

  WardrobeState copyWith({
    WardrobeStatus? status,
    List<ClothingItemEntity>? items,
    WardrobeFilter? filter,
    bool? searchOpen,
    String? Function()? message,
  }) =>
      WardrobeState(
        status: status ?? this.status,
        items: items ?? this.items,
        filter: filter ?? this.filter,
        searchOpen: searchOpen ?? this.searchOpen,
        message: message != null ? message() : this.message,
      );

  @override
  List<Object?> get props => [status, items, filter, searchOpen, message];
}
