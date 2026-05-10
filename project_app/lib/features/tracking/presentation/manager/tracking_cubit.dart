import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../requests/domain/entities/request_entity.dart';
import '../../../requests/domain/repositories/requests_repository.dart';

abstract class TrackingState {}
class TrackingInitial extends TrackingState {}
class TrackingLoading extends TrackingState {}
class TrackingLoaded extends TrackingState {
  final List<RequestEntity> requests;
  TrackingLoaded(this.requests);
}
class TrackingError extends TrackingState {
  final String message;
  TrackingError(this.message);
}

class TrackingCubit extends Cubit<TrackingState> {
  final RequestsRepository repository;

  TrackingCubit(this.repository) : super(TrackingInitial());

  Future<void> loadRequests() async {
    emit(TrackingLoading());
    final result = await repository.getRequests();
    if (isClosed) return;
    result.fold(
      (failure) => emit(TrackingError("فشل تحميل الطلبات")),
      (requests) => emit(TrackingLoaded(requests)),
    );
  }
}
