import 'package:uva_admin_app/core/constants/api_endpoints.dart';
import 'package:uva_admin_app/core/network/api_client.dart';
import '../models/pricing_model.dart';

class PricingRepository {
  final ApiClient _apiClient;

  PricingRepository(this._apiClient);

  Future<PricingModel> getPricing() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.pricing);
      return PricingModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw _apiClient.handleError(e);
    }
  }

  Future<void> updatePricing(int id, PricingUpdateRequest request) async {
    try {
      await _apiClient.dio.put(
        ApiEndpoints.updatePricing(id),
        data: request.toJson(),
      );
    } catch (e) {
      throw _apiClient.handleError(e);
    }
  }
}
