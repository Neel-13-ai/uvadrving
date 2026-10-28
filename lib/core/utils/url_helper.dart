import 'package:uva_admin_app/core/constants/api_endpoints.dart';

class UrlHelper {
  /// Appends baseUrl to relative paths returned by ASP.NET backend (e.g. /uploads/gallery/...)
  static String buildImageUrl(String? path) {
    if (path == null || path.isEmpty) {
      return '';
    }
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return '${ApiEndpoints.baseUrl}$cleanPath';
  }
}
