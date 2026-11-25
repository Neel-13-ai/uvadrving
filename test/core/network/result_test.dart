import 'package:flutter_test/flutter_test.dart';
import 'package:uva_admin_app/core/network/app_exceptions.dart';
import 'package:uva_admin_app/core/network/result.dart';

void main() {
  group('Result Class Tests', () {
    test('Success returns data and reports isSuccess = true', () {
      const Result<int, AppException> result = Success(42);

      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.dataOrNull, 42);
      expect(result.errorOrNull, isNull);

      final val = result.when(
        success: (data) => 'Value: $data',
        failure: (err) => 'Error',
      );
      expect(val, 'Value: 42');
    });

    test('Failure returns error and reports isFailure = true', () {
      final error = AppException('Resource not found', 404);
      final Result<int, AppException> result = Failure(error);

      expect(result.isSuccess, isFalse);
      expect(result.isFailure, isTrue);
      expect(result.dataOrNull, isNull);
      expect(result.errorOrNull?.message, 'Resource not found');
      expect(result.errorOrNull?.statusCode, 404);

      final val = result.when(
        success: (data) => 'Value: $data',
        failure: (err) => 'Error: ${err.message}',
      );
      expect(val, 'Error: Resource not found');
    });
  });
}
