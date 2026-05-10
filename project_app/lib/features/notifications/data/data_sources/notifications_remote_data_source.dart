import '../../../../core/network/dio_client.dart';
import '../../../../core/network/base_response.dart';
import '../models/notification_model.dart';

abstract class NotificationsRemoteDataSource {
  Future<BaseResponse<List<NotificationDto>>> getNotifications();
  Future<BaseResponse<void>> markAsRead(int id);
}

class NotificationsRemoteDataSourceImpl implements NotificationsRemoteDataSource {
  final DioClient _dioClient;

  NotificationsRemoteDataSourceImpl(this._dioClient);

  @override
  Future<BaseResponse<List<NotificationDto>>> getNotifications() async {
    final response = await _dioClient.get('Notifications');
    return BaseResponse.fromJson(
      response.data,
      (data) => (data as List)
          .map((e) => NotificationDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Future<BaseResponse<void>> markAsRead(int id) async {
    final response = await _dioClient.post('Notifications/$id/read');
    return BaseResponse.fromJson(response.data, (data) => null);
  }
}
