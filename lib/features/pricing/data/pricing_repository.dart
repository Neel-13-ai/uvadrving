import 'package:uva_admin_app/core/constants/api_endpoints.dart';
import 'package:uva_admin_app/core/network/api_client.dart';
import 'package:uva_admin_app/core/network/app_exceptions.dart';
import '../models/pricing_model.dart';

class PricingRepository {
  final ApiClient _apiClient;

  PricingRepository(this._apiClient);

  Future<PricingModel> getPricing() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.pricing);
      if (response.data is List) {
        final list = response.data as List;
        if (list.isNotEmpty) {
          final activeItem = list.firstWhere(
            (item) => (item as Map<String, dynamic>)['isActive'] == true,
            orElse: () => list.first,
          );
          return PricingModel.fromJson(activeItem as Map<String, dynamic>);
        }
      } else if (response.data is Map<String, dynamic>) {
        return PricingModel.fromJson(response.data as Map<String, dynamic>);
      }
      throw AppException('No pricing record found.');
    } catch (e) {
      throw _apiClient.handleError(e);
    }
  }

  Future<void> updatePricing(int id, PricingUpdateRequest request) async {
    try {
      await _apiClient.dio.post(
        ApiEndpoints.updatePricing(id),
        data: request.toJson(),
      );
    } catch (e) {
      throw _apiClient.handleError(e);
    }
  }
}
