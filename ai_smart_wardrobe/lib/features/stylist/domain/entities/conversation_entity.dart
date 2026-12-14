import 'package:equatable/equatable.dart';

import '../../../outfits/domain/entities/outfit_entity.dart';

enum MessageRole { user, stylist }

/// One chat bubble; stylist replies may carry an outfit card and quick
/// replies.
class MessageEntity extends Equatable {
  const MessageEntity({
    required this.id,
    required this.role,
    required this.text,
    required this.sentAt,
    this.outfit,
    this.quickReplies = const [],
  });

  final String id;
  final MessageRole role;
  final String text;
  final DateTime sentAt;
  final OutfitEntity? outfit;
  final List<String> quickReplies;

  @override
  List<Object?> get props => [id, role, text, sentAt, outfit, quickReplies];
}

class ConversationEntity extends Equatable {
  const ConversationEntity({
    required this.id,
    required this.title,
    required this.updatedAt,
    this.messages = const [],
  });

  final String id;
  final String title;
  final DateTime updatedAt;
  final List<MessageEntity> messages;

  /// Last stylist reply, for the history list.
  String get preview => messages
          .where((m) => m.role == MessageRole.stylist)
          .lastOrNull
          ?.text ??
      '';

  /// Pieces from the latest outfit, for the history thumbnails.
  OutfitEntity? get lastOutfit =>
      messages.where((m) => m.outfit != null).lastOrNull?.outfit;

  @override
  List<Object?> get props => [id, title, updatedAt, messages];
}

/// What the stylist says it's doing while it thinks, based on the question.
String thinkingLineFor(String text) {
  final t = text.toLowerCase();
  if (t.contains('pack') || t.contains('trip')) return 'Planning your capsule…';
  if (t.contains('missing') || t.contains('buy')) return 'Looking for gaps…';
  if (t.contains('tonight') || t.contains('date')) {
    return 'Checking tonight’s forecast…';
  }
  if (t.contains('tomorrow')) return 'Checking tomorrow’s forecast…';
  return 'Looking through your wardrobe…';
}
