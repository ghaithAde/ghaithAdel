// ignore_for_file: use_super_parameters

abstract class Failure {
  final String message;
  Failure(this.message);
}

class ServerFailure extends Failure {
  ServerFailure(String message) : super(message);
}

class NetworkFailure extends Failure {
  NetworkFailure() : super('No Internet Connection');
}

class AuthFailure extends Failure {
  AuthFailure(String message) : super(message);
}
