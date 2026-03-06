import 'package:core/src/infrastructure/storage/local_storage.dart';
import 'package:dio/dio.dart';

/// Interceptor to add authentication token to requests
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._localStorage);

  final LocalStorage _localStorage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _localStorage.getAccessToken();

    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Handle 401 Unauthorized - token expired
    if (err.response?.statusCode == 401) {
      // Token refresh logic would go here
      // For now, just clear the token
      _localStorage.clearTokens();
    }

    handler.next(err);
  }
}
