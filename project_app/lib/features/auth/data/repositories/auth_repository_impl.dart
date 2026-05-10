import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/exceptions.dart';
import '../data_sources/auth_remote_data_source.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, UserEntity>> login(
    String email,
    String password,
  ) async {
    try {
      final result = await remoteDataSource.login(email, password);
      if (result.success && result.data != null) {
        final userEntity = await result.data!.toEntityAndSaveToken();
        return Right(userEntity);
      } else {
        return Left(AuthFailure(result.message));
      }
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> updatePassword(
    String studentId,
    String newPassword,
  ) async {
    try {
      final result = await remoteDataSource.updatePassword(
        studentId,
        newPassword,
      );
      if (result.success) {
        return const Right(true);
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
  Future<Either<Failure, bool>> updateFcmToken(String token) async {
    try {
      final result = await remoteDataSource.updateFcmToken(token);
      if (result.success) {
        return const Right(true);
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
