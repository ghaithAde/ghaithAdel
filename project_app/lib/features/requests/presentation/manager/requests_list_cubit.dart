import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/requests_repository.dart';
import 'requests_list_state.dart';

class RequestsListCubit extends Cubit<RequestsListState> {
  final RequestsRepository repository;

  RequestsListCubit(this.repository) : super(RequestsListInitial());

  Future<void> fetchMyRequests() async {
    emit(RequestsListLoading());
    try {
      final result = await repository.getRequests();
      result.fold(
        (failure) => emit(RequestsListError(failure.message)),
        (requests) => emit(RequestsListLoaded(requests)),
      );
    } catch (e) {
      emit(RequestsListError("حدث خطأ أثناء جلب الطلبات: $e"));
    }
  }
}
