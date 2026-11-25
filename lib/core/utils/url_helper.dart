import 'package:uva_admin_app/core/constants/api_endpoints.dart';

class UrlHelper {
  /// Appends baseUrl to relative paths returned by ASP.NET backend (e.g. /uploads/gallery/...)
  /// and normalizes path mismatches between legacy DB records and static file routes.
  static String buildImageUrl(String? path) {
    if (path == null || path.trim().isEmpty) {
      return '';
    }

    String clean = path.trim();

    // Fix legacy DB path mismatch: server serves student photos at /uploads/student/
    // whereas legacy records in database were stored with plural /uploads/students/
    if (clean.contains('/uploads/students/')) {
      clean = clean.replaceAll('/uploads/students/', '/uploads/student/');
    }

    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return clean;
    }

    final relativePath = clean.startsWith('/') ? clean : '/$clean';
    return '${ApiEndpoints.baseUrl}$relativePath';
  }
}
