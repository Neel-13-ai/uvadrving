import 'package:uva_admin_app/core/constants/api_endpoints.dart';
import 'package:uva_admin_app/core/network/api_client.dart';
import 'package:uva_admin_app/core/storage/secure_storage_service.dart';
import '../models/auth_models.dart';

class AuthRepository {
  final ApiClient _apiClient;
  final SecureStorageService _storageService;

  AuthRepository({
    required ApiClient apiClient,
    required SecureStorageService storageService,
  })  : _apiClient = apiClient,
        _storageService = storageService;

  Future<LoginResponse> login(String userName, String password) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.login,
        data: LoginRequest(userName: userName, password: password).toJson(),
      );

      final loginResponse = LoginResponse.fromJson(response.data as Map<String, dynamic>);

      if (loginResponse.token != null) {
        await _storageService.saveAuthData(
          token: loginResponse.token!,
          user: loginResponse.toJson(),
        );
      }

      return loginResponse;
    } catch (e) {
      throw _apiClient.handleError(e);
    }
  }

  Future<void> logout() async {
    await _storageService.clearAuthData();
  }

  Future<bool> isLoggedIn() async {
    return await _storageService.hasToken();
  }

  Future<LoginResponse?> getStoredUser() async {
    final userMap = await _storageService.getUser();
    if (userMap != null) {
      return LoginResponse.fromJson(userMap);
    }
    return null;
  }
}
