abstract class RequestsListState {}

class RequestsListInitial extends RequestsListState {}

class RequestsListLoading extends RequestsListState {}

class RequestsListLoaded extends RequestsListState {
  final List<dynamic> requests;
  RequestsListLoaded(this.requests);
}

class RequestsListError extends RequestsListState {
  final String message;
  RequestsListError(this.message);
}
