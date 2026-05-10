class UserEntity {
  final String id;
  final String name;
  final String email;
  final bool needsPasswordReset;
  /// التوكن يُخزن مؤقتاً في الذاكرة عند أول دخول فقط.
  /// بعد إنشاء كلمة المرور الدائمة يتم حفظه في FlutterSecureStorage.
  final String token;

  UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.needsPasswordReset,
    this.token = '',
  });
}