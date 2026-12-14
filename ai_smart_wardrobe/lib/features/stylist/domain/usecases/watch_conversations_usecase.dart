import '../entities/conversation_entity.dart';
import '../repositories/stylist_repository.dart';

/// Conversation history stream.
class WatchConversationsUseCase {
  const WatchConversationsUseCase(this._repository);

  final StylistRepository _repository;

  Stream<List<ConversationEntity>> call() => _repository.watchConversations();
}
