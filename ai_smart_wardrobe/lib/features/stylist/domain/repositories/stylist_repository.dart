import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/conversation_entity.dart';

abstract class StylistRepository {
  /// Conversations, most recent first; re-emits on every change.
  Stream<List<ConversationEntity>> watchConversations();

  /// Sends [text] (starting a conversation when [conversationId] is `null`)
  /// and returns the conversation with the stylist's reply.
  Future<Either<Failure, ConversationEntity>> send({
    String? conversationId,
    required String text,
  });
}
