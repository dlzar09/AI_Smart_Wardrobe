import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/conversation_entity.dart';
import '../repositories/stylist_repository.dart';

/// Asks the stylist something and gets the updated conversation back.
class SendMessageUseCase extends UseCase<ConversationEntity, SendMessageParams> {
  const SendMessageUseCase(this._repository);

  final StylistRepository _repository;

  @override
  Future<Either<Failure, ConversationEntity>> call(SendMessageParams params) =>
      _repository.send(conversationId: params.conversationId, text: params.text);
}

class SendMessageParams extends Equatable {
  const SendMessageParams({this.conversationId, required this.text});

  final String? conversationId;
  final String text;

  @override
  List<Object?> get props => [conversationId, text];
}
