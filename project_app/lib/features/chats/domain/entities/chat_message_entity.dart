class ChatMessageEntity {
  final int id;
  final String roomName;     // اسم الغرفة (student_{universityId})
  final String senderId;
  final String messageText;
  final bool isFromAdmin;
  final DateTime sentAt;

  const ChatMessageEntity({
    required this.id,
    required this.roomName,
    required this.senderId,
    required this.messageText,
    required this.isFromAdmin,
    required this.sentAt,
  });
}
