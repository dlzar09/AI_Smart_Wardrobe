import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../domain/entities/clothing_colors.dart';
import '../../domain/entities/clothing_item_entity.dart';
import '../../domain/entities/detected_attributes_entity.dart';

/// Turns a clothing photo into tags (category, color, fabric, …).
/// A backend vision-model implementation goes alongside the local one.
abstract class ClothingAnalysisDataSource {
  Future<DetectedAttributesEntity> analyze(Uint8List imageBytes);
}

/// On-device stand-in for the AI.
///
/// The color is real (the photo's dominant non-background color); category,
/// fabric and pattern are placeholders with low confidence so the user
/// reviews them on the "Review details" screen.
class LocalClothingAnalysisDataSource implements ClothingAnalysisDataSource {
  @override
  Future<DetectedAttributesEntity> analyze(Uint8List imageBytes) async {
    final color = await _dominantColor(imageBytes);
    final colorName = color?.key ?? 'Black';
    return DetectedAttributesEntity(
      suggestedName: '$colorName top',
      category: const DetectedValue(ClothingCategory.tops, 0.55),
      subcategory: const DetectedValue('Top', 0.5),
      colorName: DetectedValue(colorName, color == null ? 0.4 : 0.9),
      colorArgb: color?.value ?? ClothingColors.palette[colorName],
      fabric: const DetectedValue('Cotton', 0.45),
      pattern: const DetectedValue('Solid', 0.7),
      seasons: const [Season.spring, Season.autumn],
      occasions: const ['Casual'],
    );
  }

  /// Average of the pixels that are not the light studio background.
  Future<MapEntry<String, int>?> _dominantColor(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 48);
      final frame = await codec.getNextFrame();
      final data =
          await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (data == null) return null;
      var r = 0, g = 0, b = 0, count = 0;
      for (var i = 0; i < data.lengthInBytes; i += 4) {
        final pr = data.getUint8(i);
        final pg = data.getUint8(i + 1);
        final pb = data.getUint8(i + 2);
        final isBackground = pr > 215 && pg > 205 && pb > 190;
        if (isBackground) continue;
        r += pr;
        g += pg;
        b += pb;
        count++;
      }
      if (count == 0) return ClothingColors.palette.entries.first;
      return ClothingColors.nearest(r ~/ count, g ~/ count, b ~/ count);
    } on Object {
      return null;
    }
  }
}
