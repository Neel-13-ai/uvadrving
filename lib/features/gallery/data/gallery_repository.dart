import 'package:dio/dio.dart';
import 'package:uva_admin_app/core/constants/api_endpoints.dart';
import 'package:uva_admin_app/core/network/api_client.dart';
import '../models/gallery_model.dart';

class GalleryRepository {
  final ApiClient _apiClient;

  GalleryRepository(this._apiClient);

  Future<List<GalleryItem>> getAdminGallery() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.galleryAdmin);
      final list = response.data as List<dynamic>;
      return list.map((item) => GalleryItem.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      throw _apiClient.handleError(e);
    }
  }

  Future<void> uploadGalleryItem({
    required String title,
    required String description,
    required int displayOrder,
    required String imagePath,
  }) async {
    try {
      final fileName = imagePath.split(RegExp(r'[/\\]')).last;
      final formData = FormData.fromMap({
        'records[0].title': title,
        'records[0].description': description,
        'records[0].displayOrder': displayOrder.toString(),
        'records[0].isActive': 'true',
        'records[0].file': await MultipartFile.fromFile(imagePath, filename: fileName),
      });

      await _apiClient.dio.post(
        ApiEndpoints.createGallery,
        data: formData,
      );
    } catch (e) {
      throw _apiClient.handleError(e);
    }
  }

  // NOTE: Backend does not expose update or delete endpoints for Gallery.
  // Only GET (list) and POST (create) are available per Swagger spec.
}
