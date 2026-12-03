import 'dart:async';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/clothing_item_entity.dart';
import '../../domain/entities/detected_attributes_entity.dart';
import '../../domain/repositories/wardrobe_repository.dart';
import '../datasources/clothing_analysis_datasource.dart';
import '../datasources/image_storage_datasource.dart';
import '../datasources/wardrobe_local_datasource.dart';
import '../models/clothing_item_model.dart';

class WardrobeRepositoryImpl implements WardrobeRepository {
  WardrobeRepositoryImpl({
    required WardrobeLocalDataSource localDataSource,
    required ImageStorageDataSource imageStorage,
    required ClothingAnalysisDataSource analysis,
  })  : _local = localDataSource,
        _images = imageStorage,
        _analysis = analysis;

  final WardrobeLocalDataSource _local;
  final ImageStorageDataSource _images;
  final ClothingAnalysisDataSource _analysis;
  final _changes = StreamController<List<ClothingItemEntity>>.broadcast();

  @override
  Future<Either<Failure, List<ClothingItemEntity>>> getItems() =>
      _guard(() async => _local.getItems());

  @override
  Stream<List<ClothingItemEntity>> watchItems() async* {
    yield (await getItems()).getOrElse(() => const []);
    yield* _changes.stream;
  }

  @override
  Future<Either<Failure, ClothingItemEntity>> getItem(String id) async {
    final result = await getItems();
    return result.flatMap((items) {
      for (final item in items) {
        if (item.id == id) return Right(item);
      }
      return const Left(CacheFailure('This piece is no longer in your wardrobe.'));
    });
  }

  @override
  Future<Either<Failure, ClothingItemEntity>> saveItem(
    ClothingItemEntity item,
  ) =>
      _guard(() async {
        final model = ClothingItemModel.fromEntity(item);
        final items = _local.getItems();
        final index = items.indexWhere((existing) => existing.id == item.id);
        if (index == -1) {
          items.insert(0, model);
        } else {
          items[index] = model;
        }
        await _persist(items);
        return model;
      });

  @override
  Future<Either<Failure, Unit>> deleteItem(String id) => _guard(() async {
        final items = _local.getItems()..removeWhere((item) => item.id == id);
        await _persist(items);
        return unit;
      });

  @override
  Future<Either<Failure, List<ClothingItemEntity>>> loadSampleWardrobe() =>
      _guard(() async {
        final existing = _local.getItems();
        final existingIds = existing.map((item) => item.id).toSet();
        final merged = [
          ...existing,
          ..._local.sampleItems().where((s) => !existingIds.contains(s.id)),
        ];
        await _persist(merged);
        return merged;
      });

  @override
  Future<Either<Failure, String>> storeImage(Uint8List bytes) =>
      _guard(() => _images.store(bytes));

  @override
  Future<Either<Failure, DetectedAttributesEntity>> analyzeImage(
    String imagePath,
  ) =>
      _guard(() async {
        final bytes = await _images.read(imagePath);
        return _analysis.analyze(bytes);
      });

  Future<void> _persist(List<ClothingItemModel> items) async {
    await _local.saveItems(items);
    _changes.add(List.unmodifiable(items));
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
