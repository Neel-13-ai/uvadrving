import 'package:flutter_test/flutter_test.dart';
import 'package:uva_admin_app/features/pricing/models/pricing_model.dart';

void main() {
  group('PricingModel', () {
    test('fromJson deserializes properly with valid json', () {
      final json = {
        'pricingId': 1,
        'courseName': 'Manual Transmission',
        'pricePerHour': 45.0,
        'currencySymbol': '\$',
        'isActive': true,
        'updatedAt': '2026-10-28T12:00:00Z',
      };

      final model = PricingModel.fromJson(json);

      expect(model.pricingId, equals(1));
      expect(model.courseName, equals('Manual Transmission'));
      expect(model.pricePerHour, equals(45.0));
      expect(model.currencySymbol, equals('\$'));
      expect(model.isActive, isTrue);
      expect(model.updatedAt, equals('2026-10-28T12:00:00Z'));
    });

    test('toJson serializes model accurately', () {
      const model = PricingModel(
        pricingId: 2,
        courseName: 'Automatic Transmission',
        pricePerHour: 50.0,
        currencySymbol: '£',
        isActive: false,
      );

      final json = model.toJson();

      expect(json['pricingId'], equals(2));
      expect(json['courseName'], equals('Automatic Transmission'));
      expect(json['pricePerHour'], equals(50.0));
      expect(json['currencySymbol'], equals('£'));
      expect(json['isActive'], isFalse);
    });

    test('PricingUpdateRequest formats json correctly', () {
      const request = PricingUpdateRequest(
        pricePerHour: 35.5,
        courseName: 'Highway Driving',
      );

      final json = request.toJson();
      expect(json['pricePerHour'], equals(35.5));
      expect(json['courseName'], equals('Highway Driving'));
      expect(json['isActive'], isTrue);
      expect(json.containsKey('currencySymbol'), isFalse);
    });
  });
}
