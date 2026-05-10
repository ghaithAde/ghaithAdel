import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/notification_model.dart';
import '../../data/repositories/notifications_repository_impl.dart';

abstract class NotificationsState {}
class NotificationsInitial extends NotificationsState {}
class NotificationsLoading extends NotificationsState {}
class NotificationsLoaded extends NotificationsState {
  final List<NotificationEntity> notifications;
  NotificationsLoaded(this.notifications);
}
class NotificationsError extends NotificationsState {
  final String message;
  NotificationsError(this.message);
}

class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationsRepository repository;

  NotificationsCubit(this.repository) : super(NotificationsInitial());

  Future<void> loadNotifications() async {
    emit(NotificationsLoading());
    final result = await repository.getNotifications();
    if (isClosed) return;
    result.fold(
      (failure) => emit(NotificationsError("فشل تحميل الإشعارات")),
      (notifications) => emit(NotificationsLoaded(notifications)),
    );
  }

  Future<void> markAsRead(int id) async {
    await repository.markAsRead(id);
    loadNotifications(); // تحديث القائمة
  }
}
