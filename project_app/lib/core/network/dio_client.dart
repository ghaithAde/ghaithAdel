// ignore_for_file: unused_catch_clause

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DioClient {
  static const String apiBaseUrl = "http://192.168.1.175:5197/api/";

  final Dio _dio;

  DioClient()
    : _dio = Dio(
        BaseOptions(
          baseUrl: apiBaseUrl,
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          // السماح لأكواد الخطأ بالمرور لكي نقرأ رسالة الخطأ من السيرفر
          validateStatus: (status) {
            return status != null && status < 500;
          },
        ),
      ) {
    // ─── Interceptor لحقن JWT تلقائياً في كل طلب ولتحديث الإشعارات ───
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('jwt_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          print('[DioClient ERROR] ${e.response?.statusCode} — ${e.message}');
          return handler.next(e);
        },
      ),
    );
  }

  /// حفظ الـ Token بعد تسجيل الدخول
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
    print('[DioClient] Token saved successfully');
  }

  /// حذف الـ Token عند تسجيل الخروج
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    print('[DioClient] Token cleared');
  }

  /// جلب الـ Token المحفوظ
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  // دالة POST عامة
  static String get serverBaseUrl {
    final apiUri = Uri.parse(apiBaseUrl);
    return apiUri
        .replace(path: '', query: '', fragment: '')
        .toString()
        .replaceAll(RegExp(r'/$'), '');
  }

  static String buildFileUrl(String pathOrUrl) {
    final trimmed = pathOrUrl.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Document URL is empty');
    }

    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.hasScheme && uri.hasAuthority) {
      return trimmed;
    }

    final normalizedPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$serverBaseUrl$normalizedPath';
  }

  Future<Response> post(String path, {dynamic data}) async {
    try {
      final response = await _dio.post(path, data: data);
      return response;
    } on DioException catch (e) {
      rethrow;
    }
  }

  // دالة GET عامة
  Future<Response> get(String path) async {
    try {
      final response = await _dio.get(path);
      return response;
    } on DioException catch (e) {
      rethrow;
    }
  }
}
