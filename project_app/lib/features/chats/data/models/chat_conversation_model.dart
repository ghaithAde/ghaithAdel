import '../../domain/entities/chat_conversation_entity.dart';

class ChatConversationModel extends ChatConversationEntity {
  const ChatConversationModel({
    required super.requestId,
    required super.requestType,
    required super.status,
    super.lastMessage,
    super.lastMessageTime,
    required super.lastMessageIsFromAdmin,
  });

  factory ChatConversationModel.fromJson(Map<String, dynamic> json) {
    return ChatConversationModel(
      requestId: json['requestId'] as int? ?? 0,
      requestType: json['requestType'] as String? ?? 'طلب',
      status: json['status'] as String? ?? 'Pending',
      lastMessage: json['lastMessage'] as String?,
      lastMessageTime: json['lastMessageTime'] != null
          ? DateTime.tryParse(json['lastMessageTime'] as String)
          : null,
      lastMessageIsFromAdmin: json['lastMessageIsFromAdmin'] as bool? ?? false,
    );
  }
}
