import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/clothing_item_entity.dart';
import '../../domain/entities/detected_attributes_entity.dart';
import '../../domain/usecases/analyze_clothing_image_usecase.dart';
import '../../domain/usecases/save_clothing_item_usecase.dart';
import '../../domain/usecases/store_clothing_image_usecase.dart';

part 'add_item_state.dart';

/// Camera / gallery → AI analysis → review → save. One instance is shared by
/// every screen of the add flow.
class AddItemCubit extends Cubit<AddItemState> {
  AddItemCubit({
    required StoreClothingImageUseCase storeImage,
    required AnalyzeClothingImageUseCase analyzeImage,
    required SaveClothingItemUseCase saveItem,
    this.stepDuration = const Duration(milliseconds: 900),
  })  : _storeImage = storeImage,
        _analyzeImage = analyzeImage,
        _saveItem = saveItem,
        super(const AddItemState());

  final StoreClothingImageUseCase _storeImage;
  final AnalyzeClothingImageUseCase _analyzeImage;
  final SaveClothingItemUseCase _saveItem;

  /// Pace of the visible checklist (the real analysis runs alongside it).
  final Duration stepDuration;

  /// Starts analysing a new photo. Ignored while one is in progress.
  Future<void> start(Uint8List bytes) async {
    if (state.status == AddItemStatus.analysing) return;
    emit(
      const AddItemState(status: AddItemStatus.analysing, progress: 0.06),
    );

    final stored = await _storeImage(bytes);
    if (isClosed) return;
    final path = stored.fold((_) => null, (p) => p);
    if (path == null) {
      emit(
        state.copyWith(
          status: AddItemStatus.failure,
          message: () => 'Could not save the photo. Try again.',
        ),
      );
      return;
    }
    emit(state.copyWith(imagePath: path));

    final analysis = _analyzeImage(path);
    for (var step = 1; step <= 3; step++) {
      await Future<void>.delayed(stepDuration);
      if (isClosed) return;
      emit(state.copyWith(completedSteps: step, progress: 0.06 + step * 0.26));
    }

    final result = await analysis;
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AddItemStatus.failure,
          message: () => failure.message,
        ),
      ),
      (detected) {
        final draft = ClothingItemEntity(
          id: 'item-${DateTime.now().microsecondsSinceEpoch}',
          name: detected.suggestedName,
          category: detected.category.value,
          subcategory: detected.subcategory?.value,
          colorName: detected.colorName?.value,
          colorArgb: detected.colorArgb,
          fabric: detected.fabric?.value,
          pattern: detected.pattern?.value,
          seasons: detected.seasons,
          occasions: detected.occasions,
          imagePath: path,
          addedAt: DateTime.now(),
          aiTagged: true,
        );
        emit(
          state.copyWith(
            status: AddItemStatus.ready,
            completedSteps: AddItemState.steps.length,
            progress: 1,
            detected: detected,
            draft: draft,
          ),
        );
      },
    );
  }

  void nameChanged(String name) {
    final draft = state.draft;
    if (draft != null) emit(state.copyWith(draft: draft.copyWith(name: name)));
  }

  Future<void> save() async {
    final draft = state.draft;
    if (draft == null || draft.name.trim().isEmpty) return;
    emit(state.copyWith(status: AddItemStatus.saving));
    final result = await _saveItem(draft.copyWith(name: draft.name.trim()));
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AddItemStatus.ready,
          message: () => failure.message,
        ),
      ),
      (item) => emit(
        state.copyWith(status: AddItemStatus.saved, savedId: item.id),
      ),
    );
  }
}
