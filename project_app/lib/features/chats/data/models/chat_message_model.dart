import '../../domain/entities/chat_message_entity.dart';

class ChatMessageModel extends ChatMessageEntity {
  const ChatMessageModel({
    required super.id,
    required super.roomName,
    required super.senderId,
    required super.messageText,
    required super.isFromAdmin,
    required super.sentAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as int? ?? 0,
      roomName: json['roomName'] as String? ?? '',
      senderId: json['senderId'] as String? ?? '',
      messageText: json['messageText'] as String? ?? '',
      isFromAdmin: json['isFromAdmin'] as bool? ?? false,
      sentAt: DateTime.tryParse(json['sentAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  factory ChatMessageModel.fromSignalR(Map<String, dynamic> data) {
    return ChatMessageModel(
      id: data['id'] as int? ?? 0,
      roomName: data['roomName'] as String? ?? '',
      senderId: data['senderId'] as String? ?? '',
      messageText: data['messageText'] as String? ?? '',
      isFromAdmin: data['isFromAdmin'] as bool? ?? false,
      sentAt: DateTime.tryParse(data['sentAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
