import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  // دالة تسجيل الدخول
  Future<Either<Failure, UserEntity>> login(String email, String password);

  // سنحتاج هذه مستقبلاً لتغيير كلمة المرور
  Future<Either<Failure, bool>> updatePassword(
    String studentId,
    String newPassword,
  );

  Future<Either<Failure, bool>> updateFcmToken(String token);
}
