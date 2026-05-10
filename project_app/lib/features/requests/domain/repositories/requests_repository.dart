import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/request_dto.dart';
import '../entities/request_entity.dart';

abstract class RequestsRepository {
  Future<Either<Failure, List<RequestEntity>>> getRequests();
  Future<Either<Failure, RequestEntity>> getRequestDetails(String id);
  Future<Either<Failure, bool>> submitRequest(RequestDto request);
  Future<Either<Failure, void>> resubmitRequest(String requestId, {String? dynamicDataJson, String? description, String? attachmentPath});
}
