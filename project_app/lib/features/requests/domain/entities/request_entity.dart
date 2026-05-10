class RequestEntity {
  final String id;
  final String title;
  final String status;
  final DateTime createdAt;
  final String description;
  final String? adminComment;
  final String? documentUrl;

  RequestEntity({
    required this.id,
    required this.title,
    required this.status,
    required this.createdAt,
    this.description = '',
    this.adminComment,
    this.documentUrl,
  });
}
