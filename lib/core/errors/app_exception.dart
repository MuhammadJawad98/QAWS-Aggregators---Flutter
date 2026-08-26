sealed class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException({
    String message = 'Unable to connect. Check your internet connection.',
    Object? cause,
  }) : super(message, cause: cause);
}

class TimeoutException extends AppException {
  const TimeoutException({
    String message = 'The request took too long. Please try again.',
    Object? cause,
  }) : super(message, cause: cause);
}

class AuthException extends AppException {
  const AuthException({
    String message = 'We could not sign you in. Please check your details.',
    Object? cause,
  }) : super(message, cause: cause);
}

class ValidationException extends AppException {
  const ValidationException(super.message, {super.cause});
}

class ImageException extends AppException {
  const ImageException({
    String message = 'We could not process this image. Please try another one.',
    Object? cause,
  }) : super(message, cause: cause);
}

class PermissionException extends AppException {
  const PermissionException({
    String message = 'Permission is required to continue.',
    Object? cause,
  }) : super(message, cause: cause);
}

class ServerException extends AppException {
  const ServerException({
    String message = 'Something went wrong on our side. Please try again.',
    Object? cause,
  }) : super(message, cause: cause);
}

class EmptyResponseException extends AppException {
  const EmptyResponseException({
    String message = 'No data was returned. Please try again.',
    Object? cause,
  }) : super(message, cause: cause);
}

class UnknownException extends AppException {
  const UnknownException({
    String message = 'Something unexpected happened. Please try again.',
    Object? cause,
  }) : super(message, cause: cause);
}

class ErrorMapper {
  ErrorMapper._();

  static AppException map(Object error) {
    if (error is AppException) return error;
    return UnknownException(cause: error);
  }

  static String userMessage(Object error) => map(error).message;
}
