import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/clothing_colors.dart';
import '../../domain/entities/clothing_item_entity.dart';
import '../../domain/usecases/get_clothing_item_usecase.dart';
import '../../domain/usecases/save_clothing_item_usecase.dart';
import '../../domain/usecases/store_clothing_image_usecase.dart';

part 'item_form_state.dart';

/// Edit Item, Add Manually and the AI review's "Edit details".
class ItemFormCubit extends Cubit<ItemFormState> {
  ItemFormCubit({
    required ItemFormMode mode,
    required GetClothingItemUseCase getItem,
    required SaveClothingItemUseCase saveItem,
    required StoreClothingImageUseCase storeImage,
  })  : _getItem = getItem,
        _saveItem = saveItem,
        _storeImage = storeImage,
        super(ItemFormState(mode: mode));

  final GetClothingItemUseCase _getItem;
  final SaveClothingItemUseCase _saveItem;
  final StoreClothingImageUseCase _storeImage;

  /// Blank form for manual entry.
  void startEmpty() => emit(state.copyWith(status: ItemFormStatus.editing));

  /// Prefill from an item already in memory (the AI draft).
  void startFrom(ClothingItemEntity item) => emit(_filled(item));

  /// Prefill from storage (Edit Item).
  Future<void> loadItem(String id) async {
    final result = await _getItem(id);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ItemFormStatus.failure,
          message: () => failure.message,
        ),
      ),
      (item) => emit(_filled(item)),
    );
  }

  ItemFormState _filled(ClothingItemEntity item) => state.copyWith(
        status: ItemFormStatus.editing,
        original: item,
        name: item.name,
        category: item.category,
        colorName: () => item.colorName,
        seasons: item.seasons.toSet(),
        occasions: item.occasions.toSet(),
        brand: item.brand ?? '',
        imagePath: item.imagePath,
      );

  void nameChanged(String value) => emit(state.copyWith(name: value));

  void categoryChanged(ClothingCategory value) =>
      emit(state.copyWith(category: value));

  void colorChanged(String value) => emit(
        state.copyWith(colorName: () => state.colorName == value ? null : value),
      );

  void toggleSeason(Season season) {
    final next = {...state.seasons};
    next.contains(season) ? next.remove(season) : next.add(season);
    emit(state.copyWith(seasons: next));
  }

  void toggleOccasion(String occasion) {
    final next = {...state.occasions};
    next.contains(occasion) ? next.remove(occasion) : next.add(occasion);
    emit(state.copyWith(occasions: next));
  }

  void brandChanged(String value) => emit(state.copyWith(brand: value));

  /// "Change photo" / "Add a photo (optional)".
  Future<void> photoPicked(Uint8List bytes) async {
    final result = await _storeImage(bytes);
    result.fold(
      (failure) => emit(state.copyWith(message: () => failure.message)),
      (path) => emit(state.copyWith(imagePath: path)),
    );
  }

  void clearMessage() => emit(state.copyWith(message: () => null));

  Future<void> save() async {
    if (!state.canSave) return;
    emit(state.copyWith(status: ItemFormStatus.saving));

    final original = state.original;
    final color = state.colorName;
    final base = original ??
        ClothingItemEntity(
          id: 'item-${DateTime.now().microsecondsSinceEpoch}',
          name: state.name.trim(),
          category: state.category!,
          imagePath: state.imagePath,
          addedAt: DateTime.now(),
        );
    final colorChanged = color != original?.colorName;
    final item = base.copyWith(
      name: state.name.trim(),
      category: state.category,
      imagePath: state.imagePath,
      // A new category invalidates the old subcategory ("Sweater" on shoes).
      subcategory: original != null && original.category != state.category
          ? () => null
          : null,
      colorName: () => color,
      colorArgb: colorChanged || original == null
          ? () => color == null ? null : ClothingColors.palette[color]
          : null,
      seasons: [
        for (final s in Season.values)
          if (state.seasons.contains(s)) s,
      ],
      occasions: [
        for (final o in ItemFormState.occasionOptions)
          if (state.occasions.contains(o)) o,
      ],
      brand: () => state.brand.trim().isEmpty ? null : state.brand.trim(),
    );

    final result = await _saveItem(item);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ItemFormStatus.editing,
          message: () => failure.message,
        ),
      ),
      (saved) => emit(
        state.copyWith(status: ItemFormStatus.saved, savedId: saved.id),
      ),
    );
  }
}
