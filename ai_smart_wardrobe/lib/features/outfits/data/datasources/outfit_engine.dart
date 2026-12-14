import 'dart:math' as math;

import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../domain/entities/formality.dart';
import '../../domain/entities/occasion.dart';
import '../../domain/entities/outfit_entity.dart';
import '../../domain/entities/outfit_failure.dart';
import '../../domain/entities/outfit_request.dart';

/// Thrown by [OutfitEngine.build] when no complete look is possible.
class IncompleteOutfitException implements Exception {
  const IncompleteOutfitException(this.failure);

  final IncompleteOutfitFailure failure;
}

/// Rule-based stand-in for the AI stylist (until a recommendation backend
/// exists). It matches each piece's formality to the occasion, dresses for
/// the temperature, keeps the palette calm, prefers pieces not worn in the
/// last few days and explains itself with a score breakdown.
class OutfitEngine {
  static const _recentDays = 3;

  static const _neutrals = {
    'Black', 'White', 'Ivory', 'Beige', 'Camel', 'Tan', 'Brown', 'Charcoal',
    'Grey', 'Navy', 'Indigo',
  };

  // ── Public API ────────────────────────────────────────────────────────────

  OutfitEntity build(OutfitRequest request) {
    final pieces = _compose(request);
    if (pieces == null) {
      throw IncompleteOutfitException(_incomplete(request));
    }
    return _finish(request, pieces);
  }

  /// Other complete looks for the same request, best first.
  List<OutfitEntity> alternatives(OutfitRequest request, {int count = 3}) {
    final results = <OutfitEntity>[];
    String key(List<ClothingItemEntity> pieces) =>
        (pieces.map((p) => p.id).toList()..sort()).join();
    // Never offer the look that is already showing.
    final current = _compose(request);
    final seen = <String>{if (current != null) key(current)};
    for (var attempt = request.attempt + 1;
        attempt < request.attempt + 12 && results.length < count;
        attempt++) {
      final pieces = _compose(request.copyWith(attempt: attempt));
      if (pieces == null) break;
      if (!seen.add(key(pieces))) continue;
      results.add(_finish(request.copyWith(attempt: attempt), pieces));
    }
    return results;
  }

  /// Pieces that could replace [piece], with the outfit's new score.
  List<ScoredItem> replacements(
    OutfitEntity outfit,
    ClothingItemEntity piece,
    OutfitRequest request,
  ) {
    final role = outfitRole(piece);
    final candidates = request.wardrobe.where(
      (i) =>
          outfitRole(i) == role &&
          !outfit.items.any((o) => o.id == i.id && o.id != piece.id),
    );
    final scored = [
      for (final c in candidates)
        ScoredItem(
          item: c,
          score: _score(
            request,
            [for (final o in outfit.items) o.id == piece.id ? c : o],
          ).total,
          isCurrent: c.id == piece.id,
        ),
    ]..sort((a, b) {
        if (a.isCurrent != b.isCurrent) return a.isCurrent ? -1 : 1;
        return b.score.compareTo(a.score);
      });
    return scored;
  }

  /// Pieces that could be added, optionally limited to [category].
  List<ScoredItem> additions(
    OutfitEntity outfit,
    OutfitRequest request, {
    ClothingCategory? category,
  }) {
    final roles = outfit.items.map(outfitRole).toSet();
    final candidates = request.wardrobe.where(
      (i) =>
          (category == null || i.category == category) &&
          !outfit.items.any((o) => o.id == i.id) &&
          // Never a second top/bottom/pair of shoes.
          (i.category == ClothingCategory.accessories ||
              i.category == ClothingCategory.outerwear ||
              !roles.contains(outfitRole(i))),
    );
    return [
      for (final c in candidates)
        ScoredItem(item: c, score: _score(request, [...outfit.items, c]).total),
    ]..sort((a, b) => b.score.compareTo(a.score));
  }

  /// Rebuilds score, title and reasoning after pieces were swapped or added.
  OutfitEntity rescore(
    OutfitEntity outfit,
    List<ClothingItemEntity> items,
    OutfitRequest request,
  ) {
    final finished = _finish(request, items);
    return finished.copyWith(id: outfit.id, title: outfit.title);
  }

  // ── Composition ───────────────────────────────────────────────────────────

  List<ClothingItemEntity>? _compose(OutfitRequest r) {
    final target = r.targetFormality;
    final avoid = r.preferences.avoidColors.toSet();
    final weekday = (r.when ?? DateTime.now()).weekday <= DateTime.friday;
    final noHeels = r.preferences.flatShoesOnWeekdays &&
        weekday &&
        r.occasion != Occasion.wedding &&
        r.occasion != Occasion.party;

    Iterable<ClothingItemEntity> pool(Set<ClothingCategory> cats) => r.wardrobe
        .where((i) => cats.contains(i.category))
        .where((i) => !avoid.contains(i.colorName));

    ClothingItemEntity? pick(
      Iterable<ClothingItemEntity> candidates, {
      int offset = 0,
      bool Function(ClothingItemEntity)? require,
      bool Function(ClothingItemEntity)? prefer,
    }) {
      final list = candidates.where((i) => require == null || require(i)).toList();
      if (list.isEmpty) return null;
      double rank(ClothingItemEntity i) =>
          _fit(formalityOf(i), target) +
          (_suitsTemperature(i, r.feltTemperature) ? 12 : 0) +
          (_fresh(i) ? 10 : 0) +
          (prefer == null || prefer(i) ? 8 : 0) +
          (r.preferences.favoriteColorIds
                  .contains(i.colorName?.toLowerCase())
              ? 4
              : 0);
      list.sort((a, b) => rank(b).compareTo(rank(a)));
      final best = rank(list.first);
      // Rotate only among pieces that are nearly as good as the best one.
      final good = list.where((i) => rank(i) >= best - 14).toList();
      return good[(r.attempt + offset) % good.length];
    }

    final pieces = <ClothingItemEntity>[];
    final dressy = target >= 3.4;
    final dresses = pool({ClothingCategory.dresses});
    final useDress = dresses.isNotEmpty &&
        (dressy ? r.attempt.isEven : r.attempt % 3 == 2);

    if (useDress) {
      pieces.add(pick(dresses)!);
    } else {
      final top = pick(pool({ClothingCategory.tops, ClothingCategory.knitwear}));
      final bottom = pick(pool({ClothingCategory.bottoms}), offset: 1);
      if (top == null || bottom == null) {
        final dress = pick(dresses);
        if (dress == null) return null;
        pieces.add(dress);
      } else {
        pieces.addAll([top, bottom]);
      }
    }

    final needsLayer = r.feltTemperature < 17 ||
        r.weather.rainy ||
        r.occasion == Occasion.businessMeeting;
    if (needsLayer) {
      final layer = pick(
        pool({ClothingCategory.outerwear}),
        offset: 2,
        prefer: (i) => r.weather.rainy
            ? i.subcategory == 'Trench coat'
            : r.occasion == Occasion.businessMeeting
                ? i.subcategory == 'Blazer'
                : i.subcategory != 'Blazer',
      );
      if (layer != null) pieces.insert(0, layer);
    }

    final shoes = pick(
      pool({ClothingCategory.shoes}),
      offset: 3,
      require: (i) =>
          (!r.occasion.needsDressyShoes || r.relaxDressCode
              ? true
              : formalityOf(i) >= 3.5) &&
          !(noHeels && i.subcategory == 'Heels') &&
          !(r.weather.rainy && i.fabric == 'Suede'),
      prefer: (i) => dressy || i.subcategory != 'Heels',
    );
    if (shoes == null) {
      if (r.occasion.needsDressyShoes && !r.relaxDressCode) return null;
    } else {
      pieces.add(shoes);
    }

    final accessories = pool({ClothingCategory.accessories}).toList()
      ..sort((a, b) => _fit(formalityOf(b), target)
          .compareTo(_fit(formalityOf(a), target)));
    final wanted = dressy ? {'Jewelry', 'Bag'} : {'Bag', 'Watch'};
    for (final role in wanted) {
      final options = accessories.where((a) => outfitRole(a) == role).toList();
      if (options.isNotEmpty) pieces.add(options[r.attempt % options.length]);
    }
    return pieces;
  }

  IncompleteOutfitFailure _incomplete(OutfitRequest r) {
    final hasTopAndBottom = r.wardrobe.any(
          (i) =>
              i.category == ClothingCategory.tops ||
              i.category == ClothingCategory.knitwear,
        ) &&
        r.wardrobe.any((i) => i.category == ClothingCategory.bottoms);
    final hasDress = r.wardrobe.any((i) => i.category == ClothingCategory.dresses);
    if (!hasTopAndBottom && !hasDress) {
      return const IncompleteOutfitFailure(
        'Add a top and a bottom (or a dress) so I can put a full outfit '
        'together.',
        missing: 'a top and a bottom',
      );
    }
    final relaxed = r.copyWith(relaxDressCode: true);
    final closestPieces = _compose(relaxed);
    final dressCode = r.dressCode == DressCode.notSure
        ? r.occasion.lower
        : 'a ${r.dressCode.label.toLowerCase()} ${r.occasion.lower}';
    final day = _dayName(r.when);
    final combos = math.max(
      3,
      r.wardrobe.where((i) => i.category == ClothingCategory.dresses).length +
          r.wardrobe
                  .where((i) => i.category == ClothingCategory.tops)
                  .length *
              2,
    );
    return IncompleteOutfitFailure(
      '${_capitalise(dressCode)} needs dressy shoes, and none in your '
      'wardrobe suit $day’s ${r.feltTemperature}° '
      '${r.weather.rainy ? 'rain ' : ''}forecast.',
      missing: 'dressy shoes',
      closest: closestPieces == null ? null : _finish(relaxed, closestPieces),
      unlocks: combos,
    );
  }

  // ── Scoring & copy ────────────────────────────────────────────────────────

  OutfitEntity _finish(OutfitRequest r, List<ClothingItemEntity> pieces) {
    final s = _score(r, pieces);
    return OutfitEntity(
      id: 'outfit-${DateTime.now().microsecondsSinceEpoch}-${r.attempt}',
      title: _title(r, pieces),
      occasion: r.occasion,
      context: r.context,
      items: List.unmodifiable(pieces),
      score: s.total,
      explanation: _explanation(r, pieces),
      breakdown: s.lines,
    );
  }

  ({int total, List<ScoreLine> lines}) _score(
    OutfitRequest r,
    List<ClothingItemEntity> pieces,
  ) {
    final target = r.targetFormality;
    final occasionFit = pieces.isEmpty
        ? 0.0
        : pieces.map((p) => _fit(formalityOf(p), target)).reduce((a, b) => a + b) /
            pieces.length;

    final hasLayer = pieces.any((p) => p.category == ClothingCategory.outerwear);
    var weather = pieces
            .map((p) => _suitsTemperature(p, r.feltTemperature) ? 100.0 : 72.0)
            .fold(0.0, (a, b) => a + b) /
        math.max(1, pieces.length);
    if (r.feltTemperature < 15 && !hasLayer) weather -= 15;
    if (r.weather.rainy && pieces.any((p) => p.fabric == 'Suede')) weather -= 20;

    final accents = pieces
        .map((p) => p.colorName)
        .whereType<String>()
        .where((c) => !_neutrals.contains(c))
        .toSet();
    var palette = accents.length <= 1 ? 95.0 : accents.length == 2 ? 85.0 : 72.0;
    if (pieces.any((p) => r.preferences.favoriteColorIds
        .contains(p.colorName?.toLowerCase()))) {
      palette += 3;
    }

    final freshness =
        70 + 30 * pieces.where(_fresh).length / math.max(1, pieces.length);

    int clamp(double v) => v.round().clamp(40, 99);
    final total = clamp(
      occasionFit * 0.4 + weather * 0.25 + palette * 0.2 + freshness * 0.15,
    );

    final layer = pieces.where((p) => p.category == ClothingCategory.outerwear);
    final when = r.evening ? 'walk home' : 'morning';
    return (
      total: total,
      lines: [
        ScoreLine(
          label: 'Occasion fit',
          value: clamp(occasionFit),
          note: occasionFit >= 88
              ? '${_mood(r)} — right for ${_article(r.occasion.lower)} '
                  '${r.occasion.lower}.'
              : formalityOf(pieces.first) < target
                  ? 'A touch casual for ${r.occasion.lower}; a dressier piece '
                      'would lift it.'
                  : 'A little dressy for ${r.occasion.lower} — it still works.',
        ),
        ScoreLine(
          label: 'Weather',
          value: clamp(weather),
          note: layer.isNotEmpty
              ? 'The ${_name(layer.first)} covers the '
                  '${r.feltTemperature}° $when.'
              : r.feltTemperature >= 18
                  ? 'Light pieces for ${r.feltTemperature}°.'
                  : 'Add a layer for the ${r.feltTemperature}° $when.',
        ),
        ScoreLine(
          label: 'Color harmony',
          value: clamp(palette),
          note: accents.isEmpty
              ? 'Calm, tonal neutrals.'
              : accents.length == 1
                  ? 'Neutrals with one ${accents.first.toLowerCase()} accent.'
                  : 'Several colors — bold, but busy.',
        ),
        ScoreLine(
          label: 'Freshness',
          value: clamp(freshness),
          note: pieces.every(_fresh)
              ? 'Nothing here was worn in the last few days.'
              : '${_capitalise(_name(pieces.firstWhere((p) => !_fresh(p))))} '
                  'was worn recently.',
        ),
      ],
    );
  }

  String _title(OutfitRequest r, List<ClothingItemEntity> pieces) {
    final key = pieces.firstWhere(
      (p) => p.category == ClothingCategory.dresses,
      orElse: () => pieces.firstWhere(
        (p) => p.category != ClothingCategory.outerwear,
        orElse: () => pieces.first,
      ),
    );
    const words = {
      'Black': 'Midnight', 'Navy': 'Navy', 'Camel': 'Camel', 'Emerald': 'Emerald',
      'Ivory': 'Soft Ivory', 'Beige': 'Sand', 'White': 'Crisp', 'Charcoal': 'Quiet',
      'Indigo': 'Indigo', 'Tan': 'Tan', 'Brown': 'Cocoa', 'Burgundy': 'Bordeaux',
      'Grey': 'Slate', 'Olive': 'Olive', 'Sage': 'Sage', 'Terracotta': 'Clay',
      'Blush': 'Blush',
    };
    final first = words[key.colorName] ?? key.colorName ?? 'Easy';
    final layered = pieces.any((p) => p.category == ClothingCategory.outerwear);
    final second = switch (r.occasion) {
      Occasion.businessMeeting => 'Authority',
      Occasion.wedding || Occasion.party || Occasion.dinner =>
        key.category == ClothingCategory.dresses ? 'Evening' : 'Occasion',
      Occasion.dateNight => key.fabric == 'Satin' ||
              pieces.any((p) => p.fabric == 'Satin')
          ? 'Satin'
          : 'Evening',
      Occasion.university => 'Campus',
      _ => layered
          ? 'Layers'
          : key.category == ClothingCategory.knitwear
              ? 'Knit'
              : 'Ease',
    };
    return '$first $second';
  }

  String _explanation(OutfitRequest r, List<ClothingItemEntity> pieces) {
    final parts = <String>[];
    final layer =
        pieces.where((p) => p.category == ClothingCategory.outerwear).firstOrNull;
    final shoes =
        pieces.where((p) => p.category == ClothingCategory.shoes).firstOrNull;
    final main = pieces.firstWhere(
      (p) => p.category != ClothingCategory.outerwear,
      orElse: () => pieces.first,
    );

    if (r.occasion == Occasion.everyday && r.context == null) {
      final opener = StringBuffer('Nothing planned today, so I kept it easy: ');
      opener.write(
        layer != null
            ? 'a ${_name(layer)} for the ${r.weather.temperature}° morning '
                'that warms to ${r.weather.high}°'
            : 'light pieces for a ${r.weather.temperature}° day',
      );
      if (shoes != null) {
        opener.write(
          shoes.subcategory == 'Heels'
              ? ', and ${_name(shoes)} to dress it up.'
              : ', and ${_name(shoes)} for walking.',
        );
      } else {
        opener.write('.');
      }
      parts.add(opener.toString());
    } else {
      parts.add(
        '${_mood(r)} for ${r.occasion.lower}: the ${_name(main)} sets the tone'
        '${layer != null ? ', and the ${_name(layer)} covers the '
            '${r.feltTemperature}° ${r.evening ? 'walk home' : 'morning'}' : ''}.',
      );
      if (shoes != null) {
        parts.add(
          shoes.subcategory == 'Heels'
              ? 'The ${_name(shoes)} keep it polished.'
              : 'The ${_name(shoes)} keep you comfortable on your feet.',
        );
      }
    }

    final forgotten = pieces.where(
      (p) =>
          p.lastWorn != null &&
          DateTime.now().difference(p.lastWorn!).inDays >= 14,
    );
    if (forgotten.isNotEmpty) {
      final p = forgotten.first;
      final weeks = DateTime.now().difference(p.lastWorn!).inDays ~/ 7;
      parts.add(
        'You haven’t worn this '
        '${(p.subcategory ?? p.category.label).toLowerCase()} in $weeks weeks.',
      );
    }
    if (r.weather.rainy) parts.add('Rain is likely, so I skipped suede.');
    return parts.join(' ');
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  static double formalityOf(ClothingItemEntity item) => itemFormality(item);

  double _fit(double formality, double target) =>
      (100 - 18 * (formality - target).abs()).clamp(40, 100).toDouble();

  bool _suitsTemperature(ClothingItemEntity item, int temperature) {
    if (item.seasons.isEmpty) return true;
    if (temperature < 15) {
      return item.seasons.contains(Season.autumn) ||
          item.seasons.contains(Season.winter);
    }
    if (temperature >= 22) {
      return item.seasons.contains(Season.spring) ||
          item.seasons.contains(Season.summer);
    }
    return true;
  }

  bool _fresh(ClothingItemEntity item) =>
      item.lastWorn == null ||
      DateTime.now().difference(item.lastWorn!).inDays >= _recentDays;

  String _mood(OutfitRequest r) {
    final t = r.targetFormality;
    if (t >= 4.3) return 'Dressed up and weather-ready';
    if (t >= 3.4) return 'Elevated but relaxed';
    if (t >= 2.6) return 'Smart and easy';
    return 'Relaxed and comfortable';
  }

  String _name(ClothingItemEntity i) =>
      '${i.colorName ?? ''} ${(i.subcategory ?? i.category.label)}'
          .trim()
          .toLowerCase();

  String _article(String word) =>
      'aeiou'.contains(word[0].toLowerCase()) ? 'an' : 'a';

  String _capitalise(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  String _dayName(DateTime? when) {
    if (when == null) return 'today';
    const days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
      'Sunday',
    ];
    final now = DateTime.now();
    if (_sameDay(when, now)) return 'today';
    return days[when.weekday - 1];
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
