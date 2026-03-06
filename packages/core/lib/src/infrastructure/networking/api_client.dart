import 'package:core/src/domain/failures/failure.dart';
import 'package:core/src/infrastructure/networking/interceptors/auth_interceptor.dart';
import 'package:core/src/infrastructure/networking/interceptors/error_interceptor.dart';
import 'package:core/src/infrastructure/networking/interceptors/logging_interceptor.dart';
import 'package:core/src/infrastructure/networking/interceptors/retry_interceptor.dart';
import 'package:core/src/infrastructure/storage/local_storage.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// API client wrapper around Dio with interceptors
@lazySingleton
class ApiClient {
  ApiClient(
    this._dio,
    this._localStorage,
  ) {
    _setupInterceptors();
  }

  final Dio _dio;
  final LocalStorage _localStorage;

  void _setupInterceptors() {
    _dio.interceptors.addAll([
      LoggingInterceptor(),
      AuthInterceptor(_localStorage),
      RetryInterceptor(_dio),
      ErrorInterceptor(),
    ]);
  }

  /// GET request
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// POST request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// PUT request
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// DELETE request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Failure _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkFailure(
          message: 'Connection timeout',
          stackTrace: error.stackTrace,
        );
      case DioExceptionType.badResponse:
        return ServerFailure(
          message: error.response?.data?['message'] as String? ??
              'Server error occurred',
          code: error.response?.statusCode?.toString(),
          stackTrace: error.stackTrace,
        );
      case DioExceptionType.cancel:
        return const UnexpectedFailure(message: 'Request cancelled');
      case DioExceptionType.connectionError:
        return NetworkFailure(stackTrace: error.stackTrace);
      case DioExceptionType.badCertificate:
        return ServerFailure(
          message: 'Invalid SSL certificate',
          stackTrace: error.stackTrace,
        );
      case DioExceptionType.unknown:
        return UnexpectedFailure(
          message: error.message ?? 'Unknown error occurred',
          stackTrace: error.stackTrace,
        );
    }
  }
}
