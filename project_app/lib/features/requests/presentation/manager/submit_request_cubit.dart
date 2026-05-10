import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/data_sources/requests_remote_data_source.dart';
import '../../data/models/request_dto.dart';
import 'submit_request_state.dart';

class SubmitRequestCubit extends Cubit<SubmitRequestState> {
  final RequestsRemoteDataSource remoteDataSource;

  SubmitRequestCubit(this.remoteDataSource) : super(SubmitRequestInitial());

  Future<void> loadStudentInfo(String universityId) async {
    emit(StudentInfoLoading());
    try {
      final response = await remoteDataSource.getStudentInfo(universityId);
      if (isClosed) return;
      if (response.success && response.data != null) {
        emit(StudentInfoLoaded(response.data!));
      } else {
        emit(StudentInfoError(response.message));
      }
    } catch (e) {
      if (isClosed) return;
      emit(StudentInfoError('فشل تحميل بيانات الطالب: $e'));
    }
  }

  Future<void> submitRequest({
    required String requestType,
    required String description,
    required Map<String, dynamic> dynamicData,
    String? attachmentPath,
  }) async {
    emit(SubmitRequestLoading());
    try {
      print('=== [Flutter Cubit] إرسال الطلب ===');
      print('RequestType: $requestType');
      print('Description: $description');
      print('DynamicData: $dynamicData');

      final requestDto = RequestDto(
        id: '', // يتم إنشاؤه في السيرفر
        title: '',
        status: '',
        createdAt: '',
        universityId: '', // لم نعد نعتمد عليه في الـ Backend
        requestType: requestType,
        description: description,
        dynamicData: dynamicData,
      );

      final response = await remoteDataSource.submitRequest(
        requestDto,
        attachmentPath: attachmentPath,
      );
      
      if (isClosed) return;

      if (response.success) {
        emit(SubmitRequestSuccess(response.message, documentData: response.data));
      } else {
        emit(SubmitRequestFailure(response.message));
      }
    } catch (e) {
      if (isClosed) return;
      emit(SubmitRequestFailure('حدث خطأ أثناء إرسال الطلب: $e'));
    }
  }

  Future<void> resubmitRequest({
    required String requestId,
    String? description,
    String? dynamicDataJson,
    String? attachmentPath,
  }) async {
    emit(SubmitRequestLoading());
    try {
      final response = await remoteDataSource.resubmitRequest(
        requestId,
        description: description,
        dynamicDataJson: dynamicDataJson,
        attachmentPath: attachmentPath,
      );
      if (isClosed) return;
      if (response.success) {
        emit(SubmitRequestSuccess(response.message));
      } else {
        emit(SubmitRequestFailure(response.message));
      }
    } catch (e) {
      if (isClosed) return;
      emit(SubmitRequestFailure('حدث خطأ أثناء إعادة إرسال الطلب: $e'));
    }
  }
}
