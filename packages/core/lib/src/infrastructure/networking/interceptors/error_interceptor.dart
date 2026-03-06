import 'package:dio/dio.dart';

/// Interceptor to handle and transform errors
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final errorMessage = _getErrorMessage(err);

    final modifiedError = err.copyWith(
      message: errorMessage,
    );

    handler.next(modifiedError);
  }

  String _getErrorMessage(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.sendTimeout:
        return 'Send timeout. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Receive timeout. The server is taking too long to respond.';
      case DioExceptionType.badResponse:
        return _parseServerError(error.response);
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      case DioExceptionType.badCertificate:
        return 'Security error. Invalid SSL certificate.';
      case DioExceptionType.unknown:
        return error.message ?? 'An unexpected error occurred.';
    }
  }

  String _parseServerError(Response<dynamic>? response) {
    if (response == null) {
      return 'Server error occurred.';
    }

    final statusCode = response.statusCode;
    final data = response.data;

    // Try to extract error message from response
    if (data is Map<String, dynamic>) {
      final message = data['message'] as String? ??
          data['error'] as String? ??
          data['detail'] as String?;

      if (message != null) {
        return message;
      }
    }

    // Fallback to status code messages
    switch (statusCode) {
      case 400:
        return 'Bad request. Please check your input.';
      case 401:
        return 'Unauthorized. Please log in again.';
      case 403:
        return 'Access forbidden.';
      case 404:
        return 'Resource not found.';
      case 409:
        return 'Conflict. The resource already exists.';
      case 422:
        return 'Validation error. Please check your input.';
      case 429:
        return 'Too many requests. Please try again later.';
      case 500:
        return 'Internal server error. Please try again later.';
      case 503:
        return 'Service unavailable. Please try again later.';
      default:
        return 'Server error occurred (${statusCode ?? "unknown"}).';
    }
  }
}
