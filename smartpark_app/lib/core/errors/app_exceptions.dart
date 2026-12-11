/// Typed app-level exceptions. Repositories translate Dio/server errors
/// into these so UI code never has to inspect raw status codes, and so
/// that no raw server error text (which could leak internal details)
/// is ever shown directly to the user without review.
class AppException implements Exception {
  AppException(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => 'AppException($code): $message';
}

class UnauthorizedException extends AppException {
  UnauthorizedException() : super('Your session has expired. Please log in again.', code: 'UNAUTHORIZED');
}

class ValidationException extends AppException {
  ValidationException(String message, {required this.fieldErrors}) : super(message, code: 'VALIDATION');
  final Map<String, String> fieldErrors;
}

class NetworkUnavailableException extends AppException {
  NetworkUnavailableException() : super('No internet connection.', code: 'NETWORK');
}

class ServerException extends AppException {
  ServerException() : super('Something went wrong on our end. Please try again.', code: 'SERVER');
}

class BookingConflictException extends AppException {
  BookingConflictException(String message) : super(message, code: 'BOOKING_CONFLICT');
}
