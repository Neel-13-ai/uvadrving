import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:uva_admin_app/core/constants/api_endpoints.dart';
import 'package:uva_admin_app/core/storage/secure_storage_service.dart';
import 'app_exceptions.dart';
import 'auth_interceptor.dart';

class ApiClient {
  late final Dio _dio;
  final SecureStorageService _storageService;

  ApiClient({
    required SecureStorageService storageService,
    void Function()? onUnauthorized,
  }) : _storageService = storageService {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 25),
        receiveTimeout: const Duration(seconds: 25),
        headers: {'Accept': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      AuthInterceptor(
        storageService: _storageService,
        onUnauthorized: onUnauthorized,
      ),
    );

    // Only log in debug mode to prevent dumping auth tokens and sensitive payloads into production logcat
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: true,
          requestBody: true,
          responseHeader: false,
          responseBody: true,
          error: true,
        ),
      );
    }
  }

  Dio get dio => _dio;

  AppException handleError(dynamic error) {
    if (error is DioException) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.connectionError) {
        return NetworkException();
      }

      final responseData = error.response?.data;
      if (responseData is Map<String, dynamic>) {
        final serverMessage =
            responseData['detail'] ??
            responseData['message'] ??
            (responseData['errors'] is Map
                ? (responseData['errors'] as Map).values
                      .expand((e) => e is List ? e : [e])
                      .join(', ')
                : null) ??
            responseData['title'];
        if (serverMessage != null &&
            serverMessage.toString().trim().isNotEmpty) {
          return AppException(
            serverMessage.toString(),
            error.response?.statusCode,
          );
        }
      }

      if (error.response?.statusCode == 401) {
        return UnauthorizedException();
      }

      if (responseData is String && responseData.isNotEmpty) {
        return AppException(responseData, error.response?.statusCode);
      }
      return ServerException(
        'Server returned error: ${error.response?.statusCode ?? 'Unknown'}',
        error.response?.statusCode,
      );
    }
    return AppException(error.toString());
  }
}
