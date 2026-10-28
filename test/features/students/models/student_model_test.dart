import 'package:flutter_test/flutter_test.dart';
import 'package:uva_admin_app/features/students/models/student_model.dart';

void main() {
  group('StudentItem', () {
    test('fromJson deserializes properly with valid json', () {
      final json = {
        'studentId': 201,
        'studentName': 'Alex Morgan',
        'description': 'Passed first time with zero faults',
        'photoFileName': 'alex.jpg',
        'photoUrl': 'https://example.com/alex.jpg',
        'isActive': true,
        'displayOrder': 1,
        'createdAt': '2026-10-28T08:00:00Z',
        'updatedAt': '2026-10-28T09:30:00Z',
      };

      final student = StudentItem.fromJson(json);

      expect(student.studentId, equals(201));
      expect(student.studentName, equals('Alex Morgan'));
      expect(student.description, equals('Passed first time with zero faults'));
      expect(student.photoUrl, equals('https://example.com/alex.jpg'));
      expect(student.isActive, isTrue);
      expect(student.displayOrder, equals(1));
    });

    test('toJson produces expected map', () {
      const student = StudentItem(
        studentId: 202,
        studentName: 'Jordan Lee',
        photoUrl: 'https://example.com/jordan.jpg',
        isActive: false,
        displayOrder: 5,
        createdAt: '2026-10-28T10:00:00Z',
      );

      final json = student.toJson();

      expect(json['studentId'], equals(202));
      expect(json['studentName'], equals('Jordan Lee'));
      expect(json['isActive'], isFalse);
      expect(json['displayOrder'], equals(5));
    });
  });
}

