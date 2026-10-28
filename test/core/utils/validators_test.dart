import 'package:flutter_test/flutter_test.dart';
import 'package:uva_admin_app/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('requiredField returns error message on empty or whitespace value', () {
      expect(Validators.requiredField(null), equals('This field is required'));
      expect(Validators.requiredField(''), equals('This field is required'));
      expect(Validators.requiredField('   '), equals('This field is required'));
      expect(Validators.requiredField('Valid', 'Custom error'), isNull);
    });

    test('positiveNumber validates correctly', () {
      expect(Validators.positiveNumber(null), equals('Please enter an amount'));
      expect(Validators.positiveNumber(''), equals('Please enter an amount'));
      expect(Validators.positiveNumber('-5'), equals('Enter a valid positive number'));
      expect(Validators.positiveNumber('0'), equals('Enter a valid positive number'));
      expect(Validators.positiveNumber('abc'), equals('Enter a valid positive number'));
      expect(Validators.positiveNumber('10.5'), isNull);
    });

    test('integerNumber validates integers', () {
      expect(Validators.integerNumber(null), equals('Please enter a number'));
      expect(Validators.integerNumber('abc'), equals('Enter a valid number'));
      expect(Validators.integerNumber('12.3'), equals('Enter a valid number'));
      expect(Validators.integerNumber('42'), isNull);
    });
  });
}
