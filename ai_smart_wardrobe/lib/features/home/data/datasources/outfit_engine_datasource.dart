import '../../../../core/error/exceptions.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../domain/entities/outfit_entity.dart';
import '../../domain/entities/weather_entity.dart';

/// Builds outfits from the wardrobe.
abstract class OutfitEngineDataSource {
  OutfitEntity suggest({
    required List<ClothingItemEntity> wardrobe,
    required WeatherEntity weather,
    required int attempt,
  });
}

/// Rule-based stand-in for the AI stylist: dresses for the temperature,
/// skips pieces worn in the last few days, and rotates choices on each
/// "Try another". Replace with the backend recommendation call later.
class RuleBasedOutfitEngine implements OutfitEngineDataSource {
  static const _recentDays = 3;

  @override
  OutfitEntity suggest({
    required List<ClothingItemEntity> wardrobe,
    required WeatherEntity weather,
    required int attempt,
  }) {
    final now = DateTime.now();
    bool fresh(ClothingItemEntity item) =>
        item.lastWorn == null ||
        now.difference(item.lastWorn!).inDays >= _recentDays;

    bool suits(ClothingItemEntity item) {
      if (item.seasons.isEmpty) return true;
      final cold = weather.temperature < 15;
      final warm = weather.temperature >= 22;
      if (cold) {
        return item.seasons.contains(Season.autumn) ||
            item.seasons.contains(Season.winter);
      }
      if (warm) {
        return item.seasons.contains(Season.spring) ||
            item.seasons.contains(Season.summer);
      }
      return true;
    }

    /// Rotates through candidates, preferring fresh, weather-suited pieces.
    ClothingItemEntity? pick(
      Iterable<ClothingItemEntity> pool, {
      int offset = 0,
      bool Function(ClothingItemEntity)? prefer,
    }) {
      final list = pool.toList()
        ..sort((a, b) {
          int rank(ClothingItemEntity i) =>
              (fresh(i) ? 0 : 2) +
              (suits(i) ? 0 : 1) +
              (prefer == null || prefer(i) ? 0 : 1);
          final byRank = rank(a).compareTo(rank(b));
          return byRank != 0 ? byRank : b.timesWorn.compareTo(a.timesWorn);
        });
      if (list.isEmpty) return null;
      final usable = list.where((i) => fresh(i) && suits(i)).length;
      final window = usable > 0 ? usable : list.length;
      return list[(attempt + offset) % window];
    }

    Iterable<ClothingItemEntity> of(Set<ClothingCategory> categories) =>
        wardrobe.where((item) => categories.contains(item.category));

    final pieces = <ClothingItemEntity>[];
    final dresses = of({ClothingCategory.dresses});
    final useDress = dresses.isNotEmpty && attempt % 3 == 2;

    if (useDress) {
      pieces.add(pick(dresses)!);
    } else {
      final top = pick(of({ClothingCategory.tops, ClothingCategory.knitwear}));
      final bottom = pick(of({ClothingCategory.bottoms}), offset: 1);
      if (top == null || bottom == null) {
        throw const CacheException(
          'Add a top and a bottom so I can put a full outfit together.',
        );
      }
      pieces.addAll([top, bottom]);
    }

    if (weather.needsLayers) {
      final layer = pick(
        of({ClothingCategory.outerwear}),
        prefer: (i) => i.subcategory != 'Blazer',
      );
      if (layer != null) pieces.insert(0, layer);
    }

    final shoes = pick(
      of({ClothingCategory.shoes}),
      prefer: (i) => useDress || i.subcategory != 'Heels',
    );
    if (shoes != null) pieces.add(shoes);

    final accessories = of({ClothingCategory.accessories}).toList();
    for (var i = 0; i < accessories.length && i < 3; i++) {
      pieces.add(accessories[(attempt + i) % accessories.length]);
    }

    return OutfitEntity(
      title: _title(pieces, weather),
      occasion: 'Everyday',
      items: pieces.toSet().toList(),
      // Stable across launches (String.hashCode is not).
      score: 88 +
          pieces
                  .expand((i) => i.id.codeUnits)
                  .fold<int>(attempt, (sum, unit) => sum + unit) %
              9,
      explanation: _explanation(pieces, weather),
    );
  }

  String _title(List<ClothingItemEntity> pieces, WeatherEntity weather) {
    final key = pieces.first;
    final color = key.colorName ?? '';
    final mood = const ['Relaxed', 'Easy', 'Soft', 'Polished'][
        key.name.length % 4];
    if (key.category == ClothingCategory.outerwear) {
      return '$mood $color Layers'.trim();
    }
    return '$mood $color ${key.subcategory ?? key.category.label}'.trim();
  }

  String _explanation(List<ClothingItemEntity> pieces, WeatherEntity weather) {
    String lower(ClothingItemEntity i) =>
        '${i.colorName ?? ''} ${(i.subcategory ?? i.category.label).toLowerCase()}'
            .trim()
            .toLowerCase();

    // Planner isn't built yet, so every day is "nothing planned".
    final parts = <String>[];
    final layerPiece = pieces.where(
      (i) => i.category == ClothingCategory.outerwear,
    );
    final shoePiece = pieces.where((i) => i.category == ClothingCategory.shoes);
    final opener = StringBuffer('Nothing planned today, so I kept it easy: ');
    if (layerPiece.isNotEmpty && weather.needsLayers) {
      opener.write(
        'a ${lower(layerPiece.first)} for the ${weather.temperature}° '
        'morning that warms to ${weather.high}°',
      );
    } else {
      opener.write('light pieces for a ${weather.temperature}° day');
    }
    if (shoePiece.isNotEmpty) {
      final pair = shoePiece.first;
      opener.write(
        pair.subcategory == 'Heels'
            ? ', and ${lower(pair)} to dress it up.'
            : ', and ${lower(pair)} for walking.',
      );
    } else {
      opener.write('.');
    }
    parts.add(opener.toString());
    final forgotten = pieces.where(
      (i) =>
          i.lastWorn != null &&
          DateTime.now().difference(i.lastWorn!).inDays >= 14,
    );
    if (forgotten.isNotEmpty) {
      final piece = forgotten.first;
      final weeks = DateTime.now().difference(piece.lastWorn!).inDays ~/ 7;
      parts.add(
        'You haven’t worn this '
        '${(piece.subcategory ?? piece.category.label).toLowerCase()} in '
        '$weeks weeks.',
      );
    }
    if (weather.rainChance >= 40) {
      parts.add('Showers are likely, so skip suede today.');
    }
    return parts.join(' ');
  }
}
