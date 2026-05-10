class ChatConversationEntity {
  final int requestId;
  final String requestType;
  final String status;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final bool lastMessageIsFromAdmin;

  const ChatConversationEntity({
    required this.requestId,
    required this.requestType,
    required this.status,
    this.lastMessage,
    this.lastMessageTime,
    required this.lastMessageIsFromAdmin,
  });
}
