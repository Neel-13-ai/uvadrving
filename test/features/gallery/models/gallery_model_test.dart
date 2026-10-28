import 'package:flutter_test/flutter_test.dart';
import 'package:uva_admin_app/features/gallery/models/gallery_model.dart';

void main() {
  group('GalleryItem', () {
    test('fromJson deserializes properly with full json payload', () {
      final json = {
        'galleryId': 101,
        'title': 'Track Practice',
        'description': 'Students practicing parking maneuvers',
        'imageFileName': 'track.jpg',
        'imageUrl': 'https://example.com/track.jpg',
        'displayOrder': 1,
        'isActive': true,
        'createdAt': '2026-10-28T09:00:00Z',
      };

      final item = GalleryItem.fromJson(json);

      expect(item.galleryId, equals(101));
      expect(item.title, equals('Track Practice'));
      expect(item.description, equals('Students practicing parking maneuvers'));
      expect(item.imageFileName, equals('track.jpg'));
      expect(item.imageUrl, equals('https://example.com/track.jpg'));
      expect(item.displayOrder, equals(1));
      expect(item.isActive, isTrue);
    });

    test('toJson serializes correctly', () {
      const item = GalleryItem(
        galleryId: 102,
        title: 'Simulator',
        imageUrl: 'https://example.com/sim.jpg',
        displayOrder: 2,
        isActive: false,
        createdAt: '2026-10-28T10:00:00Z',
      );

      final json = item.toJson();

      expect(json['galleryId'], equals(102));
      expect(json['title'], equals('Simulator'));
      expect(json['imageUrl'], equals('https://example.com/sim.jpg'));
      expect(json['displayOrder'], equals(2));
      expect(json['isActive'], isFalse);
    });
  });
}

