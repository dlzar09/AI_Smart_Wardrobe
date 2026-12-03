import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/clothing_item_entity.dart';
import '../../domain/entities/wardrobe_filter.dart';
import '../../domain/usecases/load_sample_wardrobe_usecase.dart';
import '../../domain/usecases/toggle_favorite_usecase.dart';
import '../../domain/usecases/watch_wardrobe_items_usecase.dart';

part 'wardrobe_state.dart';

/// 04 · Digital Wardrobe overview, search and filters.
class WardrobeCubit extends Cubit<WardrobeState> {
  WardrobeCubit({
    required WatchWardrobeItemsUseCase watchItems,
    required ToggleFavoriteUseCase toggleFavorite,
    required LoadSampleWardrobeUseCase loadSampleWardrobe,
  })  : _watchItems = watchItems,
        _toggleFavorite = toggleFavorite,
        _loadSample = loadSampleWardrobe,
        super(const WardrobeState());

  final WatchWardrobeItemsUseCase _watchItems;
  final ToggleFavoriteUseCase _toggleFavorite;
  final LoadSampleWardrobeUseCase _loadSample;

  StreamSubscription<List<ClothingItemEntity>>? _sub;

  void load() {
    _sub?.cancel();
    _sub = _watchItems().listen(
      (items) => emit(
        state.copyWith(status: WardrobeStatus.ready, items: items),
      ),
    );
  }

  void selectCategory(ClothingCategory? category) => emit(
        state.copyWith(filter: state.filter.copyWith(category: () => category)),
      );

  void search(String query) =>
      emit(state.copyWith(filter: state.filter.copyWith(query: query)));

  void openSearch() => emit(state.copyWith(searchOpen: true));

  /// Back from search results: clears the query and sheet filters.
  void closeSearch() => emit(
        state.copyWith(
          searchOpen: false,
          filter: WardrobeFilter(category: state.filter.category),
        ),
      );

  /// Applies the Filters sheet ("Show N items") and shows the results.
  void applyFilter(WardrobeFilter filter) => emit(
        state.copyWith(
          searchOpen: true,
          filter: filter.copyWith(query: state.filter.query),
        ),
      );

  /// "N pieces haven't been worn in 60 days": list them least-worn first.
  void showForgotten() => emit(
        state.copyWith(
          searchOpen: true,
          filter: const WardrobeFilter(sort: WardrobeSort.leastWorn),
        ),
      );

  void clearMessage() => emit(state.copyWith(message: () => null));

  Future<void> toggleFavorite(ClothingItemEntity item) async {
    final result = await _toggleFavorite(item);
    result.fold(
      (failure) => emit(state.copyWith(message: () => failure.message)),
      (_) {},
    );
  }

  Future<void> loadSampleWardrobe() async {
    final result = await _loadSample(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(message: () => failure.message)),
      (_) {},
    );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
