/// Named garment colors used for tagging, filtering and the color picker.
/// Values are swatch data, not theme tokens.
abstract final class ClothingColors {
  static const Map<String, int> palette = {
    'Black': 0xFF1C1A18,
    'White': 0xFFFFFFFF,
    'Ivory': 0xFFF2EBDB,
    'Beige': 0xFFD9C7A7,
    'Camel': 0xFFC29A6B,
    'Tan': 0xFFA86F3D,
    'Brown': 0xFF6B4A33,
    'Charcoal': 0xFF4A4846,
    'Grey': 0xFF9A9691,
    'Navy': 0xFF23304A,
    'Indigo': 0xFF2E3A5C,
    'Olive': 0xFF6B6B3A,
    'Sage': 0xFF9CAF88,
    'Emerald': 0xFF1F5E47,
    'Terracotta': 0xFFC0643F,
    'Burgundy': 0xFF6E1F2B,
    'Blush': 0xFFE8C4B8,
  };

  /// The closest named color to an RGB value (simple Euclidean distance).
  static MapEntry<String, int> nearest(int r, int g, int b) {
    MapEntry<String, int>? best;
    var bestDistance = double.infinity;
    for (final entry in palette.entries) {
      final c = entry.value;
      final dr = ((c >> 16) & 0xFF) - r;
      final dg = ((c >> 8) & 0xFF) - g;
      final db = (c & 0xFF) - b;
      final distance = (dr * dr + dg * dg + db * db).toDouble();
      if (distance < bestDistance) {
        bestDistance = distance;
        best = entry;
      }
    }
    return best!;
  }
}
