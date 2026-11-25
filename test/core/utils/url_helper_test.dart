import 'package:flutter_test/flutter_test.dart';
import 'package:uva_admin_app/core/constants/api_endpoints.dart';
import 'package:uva_admin_app/core/utils/url_helper.dart';

void main() {
  group('UrlHelper.buildImageUrl', () {
    test('returns empty string for null or empty paths', () {
      expect(UrlHelper.buildImageUrl(null), '');
      expect(UrlHelper.buildImageUrl(''), '');
      expect(UrlHelper.buildImageUrl('   '), '');
    });

    test('returns unchanged full URLs', () {
      const url = 'https://example.com/images/pic.png';
      expect(UrlHelper.buildImageUrl(url), url);
    });

    test('normalizes legacy plural /uploads/students/ to /uploads/student/', () {
      const legacyPath = '/uploads/students/sample-uuid.jpg';
      expect(
        UrlHelper.buildImageUrl(legacyPath),
        '${ApiEndpoints.baseUrl}/uploads/student/sample-uuid.jpg',
      );
    });

    test('handles standard relative paths without leading slash', () {
      expect(
        UrlHelper.buildImageUrl('uploads/gallery/pic.png'),
        '${ApiEndpoints.baseUrl}/uploads/gallery/pic.png',
      );
    });
  });
}
