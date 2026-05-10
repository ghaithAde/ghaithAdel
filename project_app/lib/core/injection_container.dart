import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/data/data_sources/auth_remote_data_source.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/domain/use_cases/login_use_case.dart';
import '../features/auth/presentation/manager/auth_cubit.dart';
import '../features/requests/data/data_sources/requests_remote_data_source.dart';
import '../features/requests/presentation/manager/submit_request_cubit.dart';
import '../features/requests/presentation/manager/requests_list_cubit.dart';
import 'network/dio_client.dart';
import 'theme/theme_cubit.dart';
import '../features/requests/data/repositories/requests_repository_impl.dart';
import '../features/requests/domain/repositories/requests_repository.dart';
import '../features/tracking/presentation/manager/tracking_cubit.dart';
import '../features/notifications/data/data_sources/notifications_remote_data_source.dart';
import '../features/notifications/data/repositories/notifications_repository_impl.dart';
import '../features/notifications/presentation/manager/notifications_cubit.dart';
import 'services/push_notification_service.dart';
// ─── Chat ───
import '../features/chats/data/data_sources/chat_remote_data_source.dart';
import '../features/chats/data/repositories/chat_repository_impl.dart';
import '../features/chats/domain/repositories/chat_repository.dart';
import '../features/chats/presentation/manager/chat_cubit.dart';
import '../features/chats/presentation/manager/conversations_cubit.dart';
import 'services/chat_signalr_service.dart';

final sl = GetIt.instance;

Future<void> init() async {
  final sharedPreferences = await SharedPreferences.getInstance();

  //! Core - Theme
  sl.registerFactory(() => ThemeCubit(sl())..loadThemeMode());

  //! Features - Auth
  sl.registerFactory(() => AuthCubit(sl(), sl()));
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl()),
  );

  //! Features - Requests
  sl.registerLazySingleton<RequestsRemoteDataSource>(
    () => RequestsRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<RequestsRepository>(
    () => RequestsRepositoryImpl(sl()),
  );
  sl.registerFactory(() => SubmitRequestCubit(sl()));
  sl.registerFactory(() => RequestsListCubit(sl()));
  sl.registerFactory(() => TrackingCubit(sl()));
  sl.registerFactory(() => NotificationsCubit(sl()));

  //! Notifications
  sl.registerLazySingleton<NotificationsRemoteDataSource>(
    () => NotificationsRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => PushNotificationService());

  //! Features - Chat (Real-time)
  sl.registerLazySingleton(() => ChatSignalRService());
  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ChatRepository>(() => ChatRepositoryImpl(sl()));
  sl.registerFactory(() => ChatCubit(sl(), sl()));
  sl.registerFactory(() => ConversationsCubit(sl()));

  //! Core
  sl.registerLazySingleton(() => DioClient());

  //! External
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => Dio());
}
