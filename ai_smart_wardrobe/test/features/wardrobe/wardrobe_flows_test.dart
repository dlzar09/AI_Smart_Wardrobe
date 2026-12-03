import 'dart:typed_data';

import 'package:ai_smart_wardrobe/core/usecases/usecase.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/data/datasources/clothing_analysis_datasource.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/data/datasources/image_storage_datasource.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/data/datasources/wardrobe_local_datasource.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/data/repositories/wardrobe_repository_impl.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/entities/clothing_item_entity.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/entities/detected_attributes_entity.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/usecases/analyze_clothing_image_usecase.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/usecases/delete_clothing_item_usecase.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/usecases/get_clothing_item_usecase.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/usecases/load_sample_wardrobe_usecase.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/usecases/save_clothing_item_usecase.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/usecases/store_clothing_image_usecase.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/usecases/toggle_favorite_usecase.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/domain/usecases/watch_wardrobe_items_usecase.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/presentation/cubit/add_item_cubit.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/presentation/cubit/clothing_detail_cubit.dart';
import 'package:ai_smart_wardrobe/features/wardrobe/presentation/cubit/item_form_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores photos in memory so tests don't touch the file system.
class _MemoryImages implements ImageStorageDataSource {
  final _store = <String, Uint8List>{};

  @override
  Future<String> store(Uint8List bytes) async {
    final path = 'memory-${_store.length}';
    _store[path] = bytes;
    return path;
  }

  @override
  Future<Uint8List> read(String imagePath) async => _store[imagePath]!;
}

/// Deterministic analysis result.
class _FixedAnalysis implements ClothingAnalysisDataSource {
  @override
  Future<DetectedAttributesEntity> analyze(Uint8List imageBytes) async =>
      const DetectedAttributesEntity(
        suggestedName: 'Camel Cashmere Crewneck',
        category: DetectedValue(ClothingCategory.knitwear, 0.98),
        subcategory: DetectedValue('Sweater', 0.98),
        colorName: DetectedValue('Camel', 0.96),
        fabric: DetectedValue('Cashmere blend', 0.84),
        seasons: [Season.autumn, Season.winter],
      );
}

void main() {
  late WardrobeRepositoryImpl repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repository = WardrobeRepositoryImpl(
      localDataSource:
          WardrobeLocalDataSourceImpl(await SharedPreferences.getInstance()),
      imageStorage: _MemoryImages(),
      analysis: _FixedAnalysis(),
    );
  });

  group('AddItemCubit', () {
    test('photo → analysis → review draft → saved item', () async {
      final cubit = AddItemCubit(
        storeImage: StoreClothingImageUseCase(repository),
        analyzeImage: AnalyzeClothingImageUseCase(repository),
        saveItem: SaveClothingItemUseCase(repository),
        stepDuration: Duration.zero,
      );
      await cubit.start(Uint8List.fromList([1, 2, 3]));
      expect(cubit.state.status, AddItemStatus.ready);
      expect(cubit.state.completedSteps, AddItemState.steps.length);
      expect(cubit.state.draft?.category, ClothingCategory.knitwear);
      expect(cubit.state.draft?.aiTagged, isTrue);

      cubit.nameChanged('My camel jumper');
      await cubit.save();
      expect(cubit.state.status, AddItemStatus.saved);

      final items = (await repository.getItems()).getOrElse(() => []);
      expect(items.single.name, 'My camel jumper');
      expect(items.single.colorName, 'Camel');
      await cubit.close();
    });
  });

  group('ItemFormCubit', () {
    ItemFormCubit form(ItemFormMode mode) => ItemFormCubit(
          mode: mode,
          getItem: GetClothingItemUseCase(repository),
          saveItem: SaveClothingItemUseCase(repository),
          storeImage: StoreClothingImageUseCase(repository),
        );

    test('manual entry needs a name and category, then saves', () async {
      final cubit = form(ItemFormMode.manual)..startEmpty();
      expect(cubit.state.canSave, isFalse);
      cubit
        ..nameChanged('Navy Wool Overcoat')
        ..categoryChanged(ClothingCategory.outerwear)
        ..colorChanged('Navy')
        ..toggleSeason(Season.winter)
        ..brandChanged('  COS ');
      expect(cubit.state.canSave, isTrue);
      await cubit.save();
      expect(cubit.state.status, ItemFormStatus.saved);

      final saved =
          (await repository.getItem(cubit.state.savedId!)).getOrElse(() => throw 0);
      expect(saved.brand, 'COS');
      expect(saved.colorArgb, isNotNull);
      expect(saved.imagePath, isEmpty);
      await cubit.close();
    });

    test('editing keeps the id and clears a mismatched subcategory', () async {
      await LoadSampleWardrobeUseCase(repository)(const NoParams());
      final cubit = form(ItemFormMode.edit);
      await cubit.loadItem('sample-2'); // Camel Cashmere Crewneck (Sweater)
      cubit.categoryChanged(ClothingCategory.tops);
      await cubit.save();
      final edited =
          (await repository.getItem('sample-2')).getOrElse(() => throw 0);
      expect(edited.category, ClothingCategory.tops);
      expect(edited.subcategory, isNull);
      expect(edited.timesWorn, 12);
      await cubit.close();
    });
  });

  group('ClothingDetailCubit', () {
    test('follows edits, marks worn and deletes', () async {
      await LoadSampleWardrobeUseCase(repository)(const NoParams());
      final cubit = ClothingDetailCubit(
        itemId: 'sample-2',
        watchItems: WatchWardrobeItemsUseCase(repository),
        toggleFavorite: ToggleFavoriteUseCase(repository),
        saveItem: SaveClothingItemUseCase(repository),
        deleteItem: DeleteClothingItemUseCase(repository),
      )..load();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.item?.name, 'Camel Cashmere Crewneck');
      expect(cubit.state.pairings, isNotEmpty);
      expect(
        cubit.state.pairings.every(
          (p) => p.category != ClothingCategory.knitwear,
        ),
        isTrue,
      );

      await cubit.markWornToday();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.item?.timesWorn, 13);

      await cubit.toggleFavorite();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.item?.isFavorite, isTrue);

      await cubit.delete();
      expect(cubit.state.status, ClothingDetailStatus.deleted);
      await cubit.close();
    });
  });
}
