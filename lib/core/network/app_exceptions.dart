class AppException implements Exception {
  final String message;
  final int? statusCode;

  AppException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class UnauthorizedException extends AppException {
  UnauthorizedException([String message = 'Session expired or invalid. Please login again.'])
      : super(message, 401);
}

class NetworkException extends AppException {
  NetworkException([super.message = 'Unable to connect to server. Please check your internet connection.']);
}

class ServerException extends AppException {
  ServerException([super.message = 'Internal server error occurred.', super.statusCode]);
}
