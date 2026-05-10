import '../../../../core/network/dio_client.dart';
import '../../../../core/network/base_response.dart';
import '../models/request_dto.dart';
import 'package:dio/dio.dart';
import 'dart:convert';

abstract class RequestsRemoteDataSource {
  // جلب قائمة الطلبات
  Future<BaseResponse<List<RequestDto>>> getRequests();
  
  // جلب تفاصيل طلب معين
  Future<BaseResponse<RequestDto>> getRequestDetails(String id);
  
  // إرسال طلب جديد واسترجاع بيانات الوثيقة
  Future<BaseResponse<Map<String, dynamic>>> submitRequest(RequestDto request, {String? attachmentPath});

  // جلب بيانات الطالب للنماذج الديناميكية
  Future<BaseResponse<Map<String, dynamic>>> getStudentInfo(String universityId);
  
  // إعادة إرسال طلب غير مكتمل
  Future<BaseResponse<void>> resubmitRequest(String requestId, {String? dynamicDataJson, String? description, String? attachmentPath});
}

class RequestsRemoteDataSourceImpl implements RequestsRemoteDataSource {
  final DioClient _dioClient;

  RequestsRemoteDataSourceImpl(this._dioClient);

  @override
  Future<BaseResponse<List<RequestDto>>> getRequests() async {
    final response = await _dioClient.get('StudentRequests/my-requests'); 
    return BaseResponse.fromJson(
      response.data,
      (data) => (data as List)
          .map((e) => RequestDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Future<BaseResponse<RequestDto>> getRequestDetails(String id) async {
    final response = await _dioClient.get('requests/$id');
    return BaseResponse.fromJson(
      response.data,
      (data) => RequestDto.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<BaseResponse<Map<String, dynamic>>> submitRequest(RequestDto request, {String? attachmentPath}) async {
    // تجهيز البيانات لإرسالها كـ FormData لتدعم رفع الملفات
    final formDataMap = {
      'RequestType': request.requestType,
      'Description': request.description,
      'DynamicDataJson': jsonEncode(request.dynamicData),
    };

    final formData = FormData.fromMap(formDataMap);

    if (attachmentPath != null && attachmentPath.isNotEmpty) {
      formData.files.add(
        MapEntry(
          'Attachment',
          await MultipartFile.fromFile(attachmentPath),
        ),
      );
    }

    // الربط مع الـ Controller الذي جهزناه في الـ ASP.NET
    final response = await _dioClient.post('RequestAction/submit', data: formData);
    
    // حماية: إذا كان الرد عبارة عن نص (مثل شاشة خطأ 500 من السيرفر) بدلاً من JSON
    if (response.data is String) {
      return BaseResponse<Map<String, dynamic>>(
        success: false, 
        message: 'حدث خطأ في السيرفر (كود: ${response.statusCode})',
      );
    }

    return BaseResponse.fromJson(
      response.data as Map<String, dynamic>,
      (data) => data as Map<String, dynamic>, // إرجاع الـ Data كما هي
    );
  }

  @override
  Future<BaseResponse<Map<String, dynamic>>> getStudentInfo(String universityId) async {
    final response = await _dioClient.get('RequestAction/student-info/$universityId');
    return BaseResponse.fromJson(
      response.data,
      (data) => data as Map<String, dynamic>,
    );
  }

  @override
  Future<BaseResponse<void>> resubmitRequest(String requestId, {String? dynamicDataJson, String? description, String? attachmentPath}) async {
    final formData = FormData.fromMap({
      if (dynamicDataJson != null) 'DynamicDataJson': dynamicDataJson,
      if (description != null) 'Description': description,
    });

    if (attachmentPath != null && attachmentPath.isNotEmpty) {
      formData.files.add(MapEntry('Attachment', await MultipartFile.fromFile(attachmentPath)));
    }

    final response = await _dioClient.post('RequestAction/$requestId/resubmit', data: formData);
    return BaseResponse.fromJson(response.data, (data) => null);
  }
}