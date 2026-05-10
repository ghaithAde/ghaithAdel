import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/chat_message_entity.dart';
import '../entities/chat_conversation_entity.dart';

abstract class ChatRepository {
  Future<Either<Failure, List<ChatMessageEntity>>> getMessages(String roomName);
  Future<Either<Failure, List<ChatConversationEntity>>> getMyConversations();
}
