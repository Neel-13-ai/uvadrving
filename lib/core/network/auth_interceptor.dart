import 'package:dio/dio.dart';
import 'package:uva_admin_app/core/storage/secure_storage_service.dart';

class AuthInterceptor extends Interceptor {
  final SecureStorageService _storageService;
  final void Function()? onUnauthorized;

  AuthInterceptor({
    required SecureStorageService storageService,
    this.onUnauthorized,
  }) : _storageService = storageService;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storageService.getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      final isAuthEndpoint =
          err.requestOptions.path.toLowerCase().contains('/api/auth/login');
      if (!isAuthEndpoint) {
        _storageService.clearAuthData();
        onUnauthorized?.call();
      }
    }
    handler.next(err);
  }
}
