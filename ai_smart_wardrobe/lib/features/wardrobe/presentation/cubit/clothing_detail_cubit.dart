import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/clothing_item_entity.dart';
import '../../domain/usecases/delete_clothing_item_usecase.dart';
import '../../domain/usecases/save_clothing_item_usecase.dart';
import '../../domain/usecases/toggle_favorite_usecase.dart';
import '../../domain/usecases/watch_wardrobe_items_usecase.dart';

part 'clothing_detail_state.dart';

/// 09 · Wardrobe — Clothing Detail. Follows the wardrobe stream so edits made
/// elsewhere show up immediately.
class ClothingDetailCubit extends Cubit<ClothingDetailState> {
  ClothingDetailCubit({
    required this.itemId,
    required WatchWardrobeItemsUseCase watchItems,
    required ToggleFavoriteUseCase toggleFavorite,
    required SaveClothingItemUseCase saveItem,
    required DeleteClothingItemUseCase deleteItem,
  })  : _watchItems = watchItems,
        _toggleFavorite = toggleFavorite,
        _saveItem = saveItem,
        _deleteItem = deleteItem,
        super(const ClothingDetailState());

  final String itemId;
  final WatchWardrobeItemsUseCase _watchItems;
  final ToggleFavoriteUseCase _toggleFavorite;
  final SaveClothingItemUseCase _saveItem;
  final DeleteClothingItemUseCase _deleteItem;

  StreamSubscription<List<ClothingItemEntity>>? _sub;

  void load() {
    _sub?.cancel();
    _sub = _watchItems().listen((items) {
      final item = items.where((i) => i.id == itemId).firstOrNull;
      emit(
        ClothingDetailState(
          status: item == null
              ? ClothingDetailStatus.missing
              : ClothingDetailStatus.ready,
          item: item,
          pairings: item == null ? const [] : _pairingsFor(item, items),
        ),
      );
    });
  }

  Future<void> toggleFavorite() async {
    final item = state.item;
    if (item != null) await _toggleFavorite(item);
  }

  Future<void> markWornToday() async {
    final item = state.item;
    if (item == null) return;
    await _saveItem(
      item.copyWith(
        timesWorn: item.timesWorn + 1,
        lastWorn: DateTime.now,
      ),
    );
  }

  Future<void> delete() async {
    final result = await _deleteItem(itemId);
    result.fold(
      (failure) => emit(state.copyWith(message: failure.message)),
      (_) => emit(state.copyWith(status: ClothingDetailStatus.deleted)),
    );
  }

  /// "Pairs well with": pieces from complementary categories that share a
  /// season or occasion, most-worn first.
  List<ClothingItemEntity> _pairingsFor(
    ClothingItemEntity item,
    List<ClothingItemEntity> all,
  ) {
    const complements = {
      ClothingCategory.tops: {
        ClothingCategory.bottoms,
        ClothingCategory.outerwear,
        ClothingCategory.shoes,
      },
      ClothingCategory.knitwear: {
        ClothingCategory.bottoms,
        ClothingCategory.outerwear,
        ClothingCategory.shoes,
      },
      ClothingCategory.bottoms: {
        ClothingCategory.tops,
        ClothingCategory.knitwear,
        ClothingCategory.shoes,
      },
      ClothingCategory.outerwear: {
        ClothingCategory.tops,
        ClothingCategory.knitwear,
        ClothingCategory.bottoms,
        ClothingCategory.dresses,
      },
      ClothingCategory.dresses: {
        ClothingCategory.outerwear,
        ClothingCategory.shoes,
        ClothingCategory.accessories,
      },
      ClothingCategory.shoes: {
        ClothingCategory.bottoms,
        ClothingCategory.dresses,
        ClothingCategory.tops,
      },
      ClothingCategory.accessories: {
        ClothingCategory.dresses,
        ClothingCategory.tops,
        ClothingCategory.outerwear,
      },
    };
    final wanted = complements[item.category]!;
    bool shares(ClothingItemEntity other) =>
        item.seasons.isEmpty ||
        other.seasons.isEmpty ||
        other.seasons.any(item.seasons.contains) ||
        other.occasions.any(item.occasions.contains);

    return all
        .where((o) => o.id != item.id && wanted.contains(o.category))
        .where(shares)
        .toList()
      ..sort((a, b) => b.timesWorn.compareTo(a.timesWorn));
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
