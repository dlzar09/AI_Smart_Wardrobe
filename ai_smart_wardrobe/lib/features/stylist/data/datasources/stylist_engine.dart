import '../../../favorites/domain/repositories/favorites_repository.dart';
import '../../../outfits/domain/entities/occasion.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import '../../../outfits/domain/entities/outfit_request.dart';
import '../../../outfits/domain/repositories/outfit_repository.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../../weather/domain/entities/weather_entity.dart';

/// What the stylist answers, plus what it needs to remember for follow-ups
/// ("Make it warmer", "Show alternatives", "Save this look").
class StylistReply {
  const StylistReply({
    required this.text,
    this.outfit,
    this.quickReplies = const [],
    this.memory,
    this.title,
  });

  final String text;
  final OutfitEntity? outfit;
  final List<String> quickReplies;

  /// Request details behind [outfit] (occasion, date, evening, attempt…).
  final Map<String, dynamic>? memory;

  /// Suggested conversation title (first exchange only).
  final String? title;
}

/// Rule-based stand-in for the AI stylist chat until a language-model backend
/// exists. It recognises the common requests (an occasion and when, packing,
/// "what's missing", follow-ups) and answers with real outfits built by the
/// shared outfit engine.
class StylistEngine {
  StylistEngine({
    required OutfitRepository outfits,
    required FavoritesRepository favorites,
  })  : _outfits = outfits,
        _favorites = favorites;

  final OutfitRepository _outfits;
  final FavoritesRepository _favorites;

  static const _followUps = ['Make it warmer', 'Show alternatives', 'Save this look'];

  Future<StylistReply> reply(
    String text, {
    Map<String, dynamic>? memory,
    OutfitEntity? lastOutfit,
  }) async {
    final t = text.toLowerCase().trim();

    if (lastOutfit != null && (t.contains('save') || t.contains('keep'))) {
      final saved = await _favorites.save(lastOutfit);
      return StylistReply(
        text: saved.isRight()
            ? 'Saved “${lastOutfit.title}” to your Favorites. You’ll find it '
                'under Profile → Favorites.'
            : 'I couldn’t save that one — try again in a moment.',
        quickReplies: const ['What should I wear tomorrow?'],
        memory: memory,
      );
    }
    if (memory != null && (t.contains('warmer') || t.contains('cold'))) {
      return _fromMemory(memory, warmer: true);
    }
    if (memory != null &&
        (t.contains('alternative') || t.contains('another') || t.contains('other'))) {
      return _fromMemory(memory, next: true);
    }
    if (t.contains('pack') || t.contains('trip') || t.contains('travel')) {
      return _packing(t);
    }
    if (t.contains('missing') || t.contains('buy') || t.contains('gap')) {
      return _gaps();
    }

    final occasion = _occasionIn(t);
    final tonight = t.contains('tonight') || t.contains('this evening');
    final tomorrow = t.contains('tomorrow');
    final time = RegExp(r'(\d{1,2})(?::(\d{2}))?\s*(am|pm)').firstMatch(t);
    if (occasion == null && !tonight && !tomorrow && !t.contains('wear')) {
      return const StylistReply(
        text: 'I can put outfits together from your wardrobe for any plan — '
            'a date, a meeting, a trip or just tomorrow. What’s coming up?',
        quickReplies: [
          'What should I wear tomorrow?',
          'I have a date tonight. What should I wear?',
          'Pack for 3 days',
        ],
      );
    }

    final now = DateTime.now();
    final date = tomorrow ? now.add(const Duration(days: 1)) : now;
    final evening = tonight || (time != null && time.group(3) == 'pm' && int.parse(time.group(1)!) >= 6);
    final timeLabel = time == null
        ? null
        : '${time.group(1)}${time.group(2) == null ? '' : ':${time.group(2)}'} '
            '${time.group(3)!.toUpperCase()}';
    final memoryOut = {
      'occasion': (occasion ?? Occasion.everyday).name,
      'date': date.toIso8601String(),
      'evening': evening,
      'attempt': 0,
      'context': timeLabel == null
          ? (tonight ? 'Tonight' : tomorrow ? 'Tomorrow' : null)
          : '${tomorrow ? 'Tomorrow' : 'Today'}, $timeLabel',
    };
    final title = switch (occasion) {
      Occasion.dateNight => 'Date night look',
      Occasion.businessMeeting =>
        timeLabel == null ? 'Meeting outfit' : 'Meeting at $timeLabel',
      Occasion.wedding => 'Wedding guest ideas',
      null => tomorrow ? 'Tomorrow’s outfit' : 'Today’s outfit',
      _ => '${occasion.label} look',
    };
    final reply = await _fromMemory(memoryOut, opener: true);
    return StylistReply(
      text: reply.text,
      outfit: reply.outfit,
      quickReplies: reply.quickReplies,
      memory: reply.memory,
      title: title,
    );
  }

  Future<StylistReply> _fromMemory(
    Map<String, dynamic> memory, {
    bool warmer = false,
    bool next = false,
    bool opener = false,
  }) async {
    final occasion = Occasion.values.byName(memory['occasion'] as String);
    final prepared = await _outfits.prepare(
      occasion: occasion,
      date: DateTime.parse(memory['date'] as String),
      evening: memory['evening'] as bool? ?? false,
      context: memory['context'] as String?,
    );
    return prepared.fold(
      (f) => StylistReply(text: f.message),
      (request) {
        final attempt = (memory['attempt'] as int? ?? 0) + (next ? 1 : 0);
        var r = request.copyWith(attempt: attempt);
        if (warmer || (memory['warmer'] as bool? ?? false)) {
          r = _colder(r);
        }
        final built = _outfits.build(r);
        final nextMemory = {...memory, 'attempt': attempt, 'warmer': warmer || (memory['warmer'] as bool? ?? false)};
        return built.fold(
          (f) => StylistReply(
            text: f.message,
            quickReplies: const ['What’s missing from my wardrobe?'],
            memory: nextMemory,
          ),
          (outfit) => StylistReply(
            text: opener
                ? _opener(r, occasion)
                : warmer
                    ? 'Here’s a warmer take — I added a layer and kept the pieces '
                        'that work at ${r.feltTemperature}°:'
                    : 'Another option from your wardrobe:',
            outfit: outfit,
            quickReplies: _followUps,
            memory: nextMemory,
          ),
        );
      },
    );
  }

  OutfitRequest _colder(OutfitRequest r) {
    final w = r.weather;
    return OutfitRequest(
      occasion: r.occasion,
      weather: WeatherEntity(
        city: w.city,
        date: w.date,
        temperature: w.temperature - 6,
        high: w.high - 6,
        low: w.low - 6,
        evening: w.evening - 6,
        condition: w.condition,
        rainChance: w.rainChance,
        windKmh: w.windKmh,
      ),
      wardrobe: r.wardrobe,
      when: r.when,
      context: r.context,
      dressCode: r.dressCode,
      preferences: r.preferences,
      attempt: r.attempt,
      evening: r.evening,
      comfortOffset: r.comfortOffset,
    );
  }

  String _opener(OutfitRequest r, Occasion occasion) {
    final w = r.weather;
    final weather = r.evening
        ? 'It’s ${w.temperature}° now and drops to ${w.evening}° by 10 PM with '
            '${w.rainy ? 'a chance of rain' : 'clear skies'}.'
        : 'It’s ${w.temperature}° rising to ${w.high}° — '
            '${w.condition.label.toLowerCase()}.';
    final vibe = occasion.formality >= 3.4
        ? 'an elevated-but-relaxed look'
        : 'something easy and comfortable';
    return '${occasion == Occasion.dateNight ? 'Lovely! ' : ''}$weather '
        'Here’s $vibe from your wardrobe:';
  }

  Future<StylistReply> _packing(String t) async {
    final days = int.tryParse(
          RegExp(r'(\d+)\s*(day|night)').firstMatch(t)?.group(1) ?? '',
        ) ??
        3;
    final city = RegExp(r'\bin ([a-z][a-z ]+)$').firstMatch(t)?.group(1);
    final prepared = await _outfits.prepare(occasion: Occasion.casualOuting);
    return prepared.fold(
      (f) => StylistReply(text: f.message),
      (request) {
        final looks = <OutfitEntity>[];
        for (var i = 0; i < days * 2 && looks.length < days; i++) {
          _outfits.build(request.copyWith(attempt: i)).fold((_) {}, looks.add);
        }
        if (looks.isEmpty) {
          return const StylistReply(
            text: 'I need a few more pieces before I can pack for you — add a '
                'top, a bottom and shoes.',
          );
        }
        final capsule = <String, ClothingItemEntity>{
          for (final o in looks)
            for (final i in o.items) i.id: i,
        }.values.toList();
        final place = city == null ? '' : ' in ${_title(city)}';
        final outfit = looks.first.copyWith(
          title: '${city == null ? 'Travel' : _title(city)} Capsule',
          items: capsule,
          context: () => '$days days$place',
          explanation: '${capsule.length} pieces that mix into $days outfits.',
        );
        return StylistReply(
          text: 'Packing list for $days days$place: ${capsule.length} pieces → '
              '${looks.length} outfits. Everything mixes, so you can repeat the '
              'layers and change tops.',
          outfit: outfit,
          quickReplies: const ['Save this look', 'What should I wear tomorrow?'],
          title: '${city == null ? 'Trip' : _title(city)} weekend',
        );
      },
    );
  }

  Future<StylistReply> _gaps() async {
    final prepared = await _outfits.prepare(occasion: Occasion.wedding);
    return prepared.fold(
      (f) => StylistReply(text: f.message),
      (request) {
        final items = request.wardrobe;
        int count(bool Function(ClothingItemEntity) test) => items.where(test).length;
        final gaps = <String>[];
        if (count((i) => i.category == ClothingCategory.shoes &&
                (i.subcategory == 'Heels' || i.subcategory == 'Loafers')) ==
            0) {
          gaps.add('a dressy shoe would unlock formal occasions');
        }
        if (count((i) => i.category == ClothingCategory.outerwear) < 2) {
          gaps.add('a second layer (a trench or blazer) adds range');
        }
        if (count((i) => i.category == ClothingCategory.bottoms) < 3) {
          gaps.add('another neutral bottom doubles your combinations');
        }
        if (count((i) => i.category == ClothingCategory.dresses) == 0) {
          gaps.add('one simple dress covers dinners and weddings');
        }
        final text = gaps.isEmpty
            ? 'Your wardrobe covers the basics well — I can build looks for every '
                'occasion from what you have.'
            : 'Looking at your ${items.length} pieces: ${gaps.join('; ')}.';
        return StylistReply(
          text: text,
          quickReplies: const ['What should I wear tomorrow?'],
          title: 'What’s missing?',
        );
      },
    );
  }

  Occasion? _occasionIn(String t) {
    if (t.contains('date')) return Occasion.dateNight;
    if (t.contains('meeting') || t.contains('interview') || t.contains('office') || t.contains('work')) {
      return Occasion.businessMeeting;
    }
    if (t.contains('wedding')) return Occasion.wedding;
    if (t.contains('party')) return Occasion.party;
    if (t.contains('dinner')) return Occasion.dinner;
    if (t.contains('class') || t.contains('university') || t.contains('campus')) {
      return Occasion.university;
    }
    if (t.contains('brunch') || t.contains('coffee') || t.contains('casual')) {
      return Occasion.casualOuting;
    }
    return null;
  }

  String _title(String s) =>
      s.split(' ').map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join(' ');
}

