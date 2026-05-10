import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/entities/chat_conversation_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../data_sources/chat_remote_data_source.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource _dataSource;
  ChatRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, List<ChatMessageEntity>>> getMessages(String roomName) async {
    try {
      final messages = await _dataSource.getMessages(roomName);
      return Right(messages);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ChatConversationEntity>>> getMyConversations() async {
    try {
      final conversations = await _dataSource.getMyConversations();
      return Right(conversations);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
