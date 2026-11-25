import 'package:flutter_test/flutter_test.dart';
import 'package:uva_admin_app/features/auth/models/auth_models.dart';

void main() {
  group('Auth Models', () {
    test('LoginRequest toJson produces expected map', () {
      const request = LoginRequest(userName: 'admin', password: 'password123');
      final json = request.toJson();

      expect(json['userName'], equals('admin'));
      expect(json['password'], equals('password123'));
    });

    test('LoginResponse deserializes with token key', () {
      final json = {
        'token': 'jwt_test_token',
        'userId': 1,
        'userName': 'admin',
        'fullName': 'Admin User',
      };

      final response = LoginResponse.fromJson(json);

      expect(response.token, equals('jwt_test_token'));
      expect(response.userId, equals(1));
      expect(response.userName, equals('admin'));
      expect(response.fullName, equals('Admin User'));
    });

    test('LoginResponse deserializes with accessToken key from server', () {
      final json = {
        'accessToken': 'jwt_server_token',
        'expiresAtUtc': '2026-11-16T18:46:42Z',
        'userName': 'admin',
        'fullName': 'UVA Administrator',
      };

      final response = LoginResponse.fromJson(json);

      expect(response.token, equals('jwt_server_token'));
      expect(response.userName, equals('admin'));
      expect(response.fullName, equals('UVA Administrator'));
      expect(response.toJson()['accessToken'], equals('jwt_server_token'));
    });
  });
}
