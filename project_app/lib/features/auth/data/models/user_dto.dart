import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/user_entity.dart';
import '../../../../core/network/dio_client.dart';

class UserDto {
  final String id;
  final String name;
  final String email;
  final String department;
  final bool needsPasswordReset;
  final String token;

  UserDto({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
    required this.needsPasswordReset,
    required this.token,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) {
    // استخراج التوكن من الاستجابة الكاملة (يكون على المستوى الأعلى)
    final token = json['token'] ?? '';

    // البيانات تكون داخل حقل "data"
    final data = json['data'] as Map<String, dynamic>? ?? json;

    return UserDto(
      id: data['universityId']?.toString() ?? '',
      name: data['fullName'] ?? '',
      email: data['email'] ?? '',
      department: data['department'] ?? '',
      needsPasswordReset: data['needsPasswordReset'] ?? false,
      token: token,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'universityId': id,
      'fullName': name,
      'email': email,
      'department': department,
      'needsPasswordReset': needsPasswordReset,
    };
  }

  Future<UserEntity> toEntityAndSaveToken() async {
    if (token.isNotEmpty && !needsPasswordReset) {
      await DioClient.saveToken(token);
      // ─── حفظ universityId للاستخدام في الدردشة وغيرها ───
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('university_id', id);
    }
    return UserEntity(
      id: id,
      name: name,
      email: email,
      token: token,
      needsPasswordReset: needsPasswordReset,
    );
  }

  UserEntity toEntity() {
    return UserEntity(
      id: id,
      name: name,
      email: email,
      needsPasswordReset: needsPasswordReset,
    );
  }
}

