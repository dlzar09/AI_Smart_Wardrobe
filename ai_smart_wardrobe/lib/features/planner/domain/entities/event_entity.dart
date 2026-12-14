import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

import '../../../outfits/domain/entities/occasion.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';

/// A planned occasion (calendar event) and the outfit chosen for it.
class EventEntity extends Equatable {
  const EventEntity({
    required this.id,
    required this.name,
    required this.occasion,
    required this.start,
    this.end,
    this.location,
    this.dressCode = DressCode.notSure,
    this.remind = true,
    this.outfit,
    this.plannedAt,
  });

  final String id;
  final String name;
  final Occasion occasion;
  final DateTime start;
  final DateTime? end;
  final String? location;
  final DressCode dressCode;

  /// "Event reminders": nudge the night before.
  final bool remind;

  /// The selected outfit; `null` until one is planned.
  final OutfitEntity? outfit;
  final DateTime? plannedAt;

  bool get isPlanned => outfit != null;

  bool get isEvening => start.hour >= 17;

  /// "7:30 PM" or "4:00 – 11:00 PM".
  String get timeLabel {
    final f = DateFormat.jm();
    if (end == null) return f.format(start);
    final sameHalf = (start.hour < 12) == (end!.hour < 12);
    final startText = sameHalf ? DateFormat('h:mm').format(start) : f.format(start);
    return '$startText – ${f.format(end!)}';
  }

  /// "7:30 PM · Le Marais"
  String get subtitle =>
      [timeLabel, if (location != null && location!.isNotEmpty) location!]
          .join(' · ');

  /// Context line used on outfits: "Studio visit, 10 AM".
  String get outfitContext =>
      '$name, ${DateFormat(start.minute == 0 ? 'h a' : 'h:mm a').format(start)}';

  EventEntity copyWith({
    String? name,
    Occasion? occasion,
    DateTime? start,
    DateTime? Function()? end,
    String? Function()? location,
    DressCode? dressCode,
    bool? remind,
    OutfitEntity? Function()? outfit,
    DateTime? Function()? plannedAt,
  }) =>
      EventEntity(
        id: id,
        name: name ?? this.name,
        occasion: occasion ?? this.occasion,
        start: start ?? this.start,
        end: end != null ? end() : this.end,
        location: location != null ? location() : this.location,
        dressCode: dressCode ?? this.dressCode,
        remind: remind ?? this.remind,
        outfit: outfit != null ? outfit() : this.outfit,
        plannedAt: plannedAt != null ? plannedAt() : this.plannedAt,
      );

  @override
  List<Object?> get props => [
        id,
        name,
        occasion,
        start,
        end,
        location,
        dressCode,
        remind,
        outfit,
        plannedAt,
      ];
}
