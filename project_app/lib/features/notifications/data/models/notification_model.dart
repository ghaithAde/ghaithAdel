class NotificationEntity {
  final int id;
  final String title;
  final String message;
  final bool isRead;
  final DateTime createdAt;
  final String? attachmentUrl;

  NotificationEntity({
    required this.id,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
    this.attachmentUrl,
  });
}

class NotificationDto {
  final int id;
  final String title;
  final String message;
  final bool isRead;
  final String createdAt;
  final String? attachmentUrl;

  NotificationDto({
    required this.id,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
    this.attachmentUrl,
  });

  factory NotificationDto.fromJson(Map<String, dynamic> json) {
    return NotificationDto(
      id: json['id'] ?? json['Id'],
      title: json['title'] ?? json['Title'] ?? '',
      message: json['message'] ?? json['Message'] ?? '',
      isRead: json['isRead'] ?? json['IsRead'] ?? false,
      createdAt: json['createdAt'] ?? json['CreatedAt'] ?? '',
      attachmentUrl: json['attachmentUrl'] ?? json['AttachmentUrl'],
    );
  }

  NotificationEntity toEntity() {
    return NotificationEntity(
      id: id,
      title: title,
      message: message,
      isRead: isRead,
      createdAt: DateTime.tryParse(createdAt) ?? DateTime.now(),
      attachmentUrl: attachmentUrl,
    );
  }
}
