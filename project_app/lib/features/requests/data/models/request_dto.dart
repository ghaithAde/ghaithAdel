import '../../domain/entities/request_entity.dart';

class RequestDto {
  final String id;
  final String title;
  final String status;
  final String createdAt;
  final String? description;
  final String? adminComment;
  final String? documentUrl;

  // الحقول الإضافية للإرسال
  final String? universityId;
  final String? requestType;
  final Map<String, dynamic>? dynamicData;

  RequestDto({
    required this.id,
    required this.title,
    required this.status,
    required this.createdAt,
    this.description,
    this.adminComment,
    this.documentUrl,
    this.universityId,
    this.requestType,
    this.dynamicData,
  });

  factory RequestDto.fromJson(Map<String, dynamic> json) {
    return RequestDto(
      id: (json['id'] ?? json['Id'])?.toString() ?? '',
      title:
          json['title'] ??
          json['Title'] ??
          json['requestType'] ??
          json['RequestType'] ??
          '',
      status: (json['status'] ?? json['Status'])?.toString() ?? '',
      createdAt: json['createdAt'] ?? json['CreatedAt'] ?? '',
      description: json['description'] ?? json['Description'],
      adminComment: json['adminComment'] ?? json['AdminComment'],
      documentUrl:
          json['documentUrl'] ??
          json['DocumentUrl'] ??
          json['documentPath'] ??
          json['DocumentPath'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'universityId': universityId,
      'requestType': requestType,
      'description': description,
      'dynamicData': dynamicData,
    };
  }

  RequestEntity toEntity() {
    return RequestEntity(
      id: id,
      title: title,
      status: status,
      createdAt: DateTime.tryParse(createdAt) ?? DateTime.now(),
      description: description ?? '',
      adminComment: adminComment,
      documentUrl: documentUrl,
    );
  }
}
