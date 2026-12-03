import 'package:equatable/equatable.dart';

import 'clothing_item_entity.dart';

/// One AI-detected attribute and how sure the model is (0–1).
class DetectedValue<T> extends Equatable {
  const DetectedValue(this.value, this.confidence);

  final T value;
  final double confidence;

  /// Shown as "96%" next to the value.
  int get percent => (confidence * 100).round();

  @override
  List<Object?> get props => [value, confidence];
}

/// Result of analysing a clothing photo.
class DetectedAttributesEntity extends Equatable {
  const DetectedAttributesEntity({
    required this.suggestedName,
    required this.category,
    this.subcategory,
    this.colorName,
    this.colorArgb,
    this.fabric,
    this.pattern,
    this.seasons = const [],
    this.occasions = const [],
    this.backgroundRemoved = false,
  });

  final String suggestedName;
  final DetectedValue<ClothingCategory> category;
  final DetectedValue<String>? subcategory;
  final DetectedValue<String>? colorName;
  final int? colorArgb;
  final DetectedValue<String>? fabric;
  final DetectedValue<String>? pattern;
  final List<Season> seasons;
  final List<String> occasions;
  final bool backgroundRemoved;

  int get attributeCount => [
        category,
        subcategory,
        colorName,
        fabric,
        pattern,
      ].whereType<Object>().length +
      (seasons.isEmpty ? 0 : 1) +
      (occasions.isEmpty ? 0 : 1);

  @override
  List<Object?> get props => [
        suggestedName,
        category,
        subcategory,
        colorName,
        colorArgb,
        fabric,
        pattern,
        seasons,
        occasions,
        backgroundRemoved,
      ];
}
