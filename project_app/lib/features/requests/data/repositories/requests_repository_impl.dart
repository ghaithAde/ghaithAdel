import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/exceptions.dart';
import '../data_sources/requests_remote_data_source.dart';
import '../models/request_dto.dart'; // هذا السطر هو الحل لمشكلة عدم التعرف على RequestDto
import '../../domain/entities/request_entity.dart';
import '../../domain/repositories/requests_repository.dart';

class RequestsRepositoryImpl implements RequestsRepository {
  final RequestsRemoteDataSource remoteDataSource;

  RequestsRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<RequestEntity>>> getRequests() async {
    try {
      final result = await remoteDataSource.getRequests();
      if (result.success && result.data != null) {
        // تحويل كل Dto قادم من السيرفر إلى Entity ليستخدم في واجهات التطبيق
        return Right(result.data!.map((dto) => dto.toEntity()).toList());
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, RequestEntity>> getRequestDetails(String id) async {
    try {
      final result = await remoteDataSource.getRequestDetails(id);
      if (result.success && result.data != null) {
        return Right(result.data!.toEntity());
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> submitRequest(RequestDto request) async {
    try {
      // إرسال البيانات للسيرفر (ASP.NET Core) عبر الـ DataSource
      final result = await remoteDataSource.submitRequest(request);

      if (result.success) {
        return const Right(true);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      // التعامل مع أخطاء الشبكة (مثلاً الهاتف غير متصل بنفس شبكة الكمبيوتر)
      return Left(
        ServerFailure("فشل الاتصال بالسيرفر، تأكد من إعدادات الـ IP والشبكة"),
      );
    }
  }
  @override
  Future<Either<Failure, void>> resubmitRequest(String requestId, {String? dynamicDataJson, String? description, String? attachmentPath}) async {
    try {
      final result = await remoteDataSource.resubmitRequest(
        requestId,
        dynamicDataJson: dynamicDataJson,
        description: description,
        attachmentPath: attachmentPath,
      );
      if (result.success) {
        return const Right(null);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
