import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/use_cases/login_use_case.dart';
import '../../domain/repositories/auth_repository.dart'; // أضف هذا الاستيراد
import 'auth_state.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/push_notification_service.dart';
import '../../../../core/injection_container.dart';
class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase loginUseCase;
  final AuthRepository
  authRepository; // أضفنا المستودع هنا ليتم استخدامه في التحديث

  // تحديث الـ Constructor
  AuthCubit(this.loginUseCase, this.authRepository) : super(AuthInitial());



  Future<void> login(String email, String password) async {
    emit(AuthLoading());
    final result = await loginUseCase(email, password);

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) async {
        // إذا نجح تسجيل الدخول، نجلب التوكن ونرسله للخادم
        try {
          final pushService = sl<PushNotificationService>();
          final fcmToken = await pushService.getFcmToken();
          if (fcmToken != null) {
            await authRepository.updateFcmToken(fcmToken);
          }
        } catch (e) {
          print("Failed to send FCM token: $e");
        }
        
        emit(AuthSuccess(user));
      },
    );
  }

  Future<void> updatePassword(String studentId, String newPassword) async {
    emit(AuthLoading());

    // الآن authRepository أصبح معرفاً ومتاحاً للاستخدام
    final result = await authRepository.updatePassword(studentId, newPassword);

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (success) => emit(AuthPasswordUpdated()),
    );
  }

  Future<void> logout() async {
    await DioClient.clearToken();
    emit(AuthInitial());
  }
}
