import '../../../../core/network/dio_client.dart';
import '../../../../core/network/base_response.dart';
import '../models/user_dto.dart';

// 1. التعريف (Interface) يكون في الأعلى خارج أي كلاس آخر
abstract class AuthRemoteDataSource {
  Future<BaseResponse<UserDto>> login(String email, String password);
  Future<BaseResponse<bool>> updatePassword(
    String studentId,
    String newPassword,
  );
  Future<BaseResponse<bool>> updateFcmToken(String token);
}

// 2. التنفيذ (Implementation)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final DioClient _dioClient;
  AuthRemoteDataSourceImpl(this._dioClient);

  @override
  Future<BaseResponse<UserDto>> login(String email, String password) async {
    try {
      print("--- [START LOGIN] ---");
      print("Email: $email");

      final response = await _dioClient.post(
        'Auth/login',
        data: {'Email': email.trim(), 'Password': password.trim()},
      );

      print("--- [LOGIN SUCCESS] ---");
      return BaseResponse.fromJson(
        response.data,
        (_) => UserDto.fromJson(response.data as Map<String, dynamic>),
      );
    } catch (e) {
      print("--- [LOGIN ERROR] ---");
      print("Exception: $e");
      rethrow;
    }
  }

  @override
  Future<BaseResponse<bool>> updatePassword(
    String studentId,
    String newPassword,
  ) async {
    try {
      // أوامر الطباعة للتتبع في الـ Terminal
      print("--- [START UPDATE PASSWORD] ---");
      print("Target Student ID (from Flutter): $studentId");
      print("New Password Length: ${newPassword.length}");

      final response = await _dioClient.post(
        'Auth/update-password',
        data: {
          'StudentId': studentId, // المفتاح بحرف كبير ليطابق C#
          'NewPassword': newPassword,
        },
      );

      print("--- [UPDATE SUCCESS] ---");
      print("Server Raw Response: ${response.data}");

      return BaseResponse.fromJson(response.data, (data) => true);
    } catch (e) {
      print("--- [UPDATE ERROR] ---");
      print("Detailed Exception: $e");
      rethrow;
    }
  }

  @override
  Future<BaseResponse<bool>> updateFcmToken(String token) async {
    try {
      final response = await _dioClient.post(
        'Auth/update-fcm-token',
        data: {'Token': token},
      );
      return BaseResponse.fromJson(response.data, (data) => true);
    } catch (e) {
      print("Error updating FCM token: $e");
      rethrow;
    }
  }
}
