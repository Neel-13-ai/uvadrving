import 'package:dio/dio.dart';
import 'package:uva_admin_app/core/constants/api_endpoints.dart';
import 'package:uva_admin_app/core/network/api_client.dart';
import '../models/student_model.dart';

class StudentRepository {
  final ApiClient _apiClient;

  StudentRepository(this._apiClient);

  Future<List<StudentItem>> getAdminStudents() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.studentsAdmin);
      final list = response.data as List<dynamic>;
      return list.map((item) => StudentItem.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      throw _apiClient.handleError(e);
    }
  }

  Future<void> createStudent({
    required String studentName,
    required String description,
    required int displayOrder,
    required String photoPath,
  }) async {
    try {
      final fileName = photoPath.split(RegExp(r'[/\\]')).last;
      final formData = FormData.fromMap({
        'StudentName': studentName,
        'Description': description,
        'DisplayOrder': displayOrder.toString(),
        'Photo': await MultipartFile.fromFile(photoPath, filename: fileName),
      });

      await _apiClient.dio.post(
        ApiEndpoints.createStudent,
        data: formData,
      );
    } catch (e) {
      throw _apiClient.handleError(e);
    }
  }

  Future<void> updateStudent({
    required int id,
    required String studentName,
    required String description,
    required bool isActive,
    required int displayOrder,
    String? photoPath,
  }) async {
    try {
      final map = <String, dynamic>{
        'StudentName': studentName,
        'Description': description,
        'IsActive': isActive.toString(),
        'DisplayOrder': displayOrder.toString(),
      };

      if (photoPath != null && photoPath.isNotEmpty) {
        final fileName = photoPath.split(RegExp(r'[/\\]')).last;
        map['Photo'] = await MultipartFile.fromFile(photoPath, filename: fileName);
      }

      final formData = FormData.fromMap(map);

      await _apiClient.dio.put(
        ApiEndpoints.updateStudent(id),
        data: formData,
      );
    } catch (e) {
      throw _apiClient.handleError(e);
    }
  }

  Future<void> deleteStudent(int id) async {
    try {
      await _apiClient.dio.delete(ApiEndpoints.deleteStudent(id));
    } catch (e) {
      throw _apiClient.handleError(e);
    }
  }
}
