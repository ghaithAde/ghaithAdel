abstract class SubmitRequestState {}

class SubmitRequestInitial extends SubmitRequestState {}

class StudentInfoLoading extends SubmitRequestState {}

class StudentInfoLoaded extends SubmitRequestState {
  final Map<String, dynamic> studentInfo;
  StudentInfoLoaded(this.studentInfo);
}

class StudentInfoError extends SubmitRequestState {
  final String message;
  StudentInfoError(this.message);
}

class SubmitRequestLoading extends SubmitRequestState {}

class SubmitRequestSuccess extends SubmitRequestState {
  final String message;
  final Map<String, dynamic>? documentData;
  SubmitRequestSuccess(this.message, {this.documentData});
}

class SubmitRequestFailure extends SubmitRequestState {
  final String error;
  SubmitRequestFailure(this.error);
}
