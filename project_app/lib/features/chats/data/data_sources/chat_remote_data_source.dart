import '../../../../core/network/dio_client.dart';
import '../models/chat_message_model.dart';
import '../models/chat_conversation_model.dart';

abstract class ChatRemoteDataSource {
  Future<List<ChatMessageModel>> getMessages(String roomName);
  Future<List<ChatConversationModel>> getMyConversations();
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final DioClient _dioClient;
  ChatRemoteDataSourceImpl(this._dioClient);

  @override
  Future<List<ChatMessageModel>> getMessages(String roomName) async {
    final response = await _dioClient.get('Chat/room/$roomName/messages');
    final data = response.data['data'] as List<dynamic>;
    return data.map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<ChatConversationModel>> getMyConversations() async {
    final response = await _dioClient.get('Chat/my-conversations');
    final data = response.data['data'] as List<dynamic>;
    return data.map((e) => ChatConversationModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}
