import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uva_admin_app/features/auth/providers/auth_provider.dart';
import '../data/pricing_repository.dart';
import '../models/pricing_model.dart';

final pricingRepositoryProvider = Provider<PricingRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return PricingRepository(apiClient);
});

class PricingNotifier extends Notifier<AsyncValue<PricingModel>> {
  @override
  AsyncValue<PricingModel> build() {
    Future.microtask(() => fetchPricing());
    return const AsyncValue.loading();
  }

  PricingRepository get _repository => ref.read(pricingRepositoryProvider);

  Future<void> fetchPricing() async {
    state = const AsyncValue.loading();
    try {
      final pricing = await _repository.getPricing();
      state = AsyncValue.data(pricing);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> updatePricing({
    required int id,
    required double pricePerHour,
    String? courseName,
    String? currencySymbol,
  }) async {
    try {
      final request = PricingUpdateRequest(
        pricePerHour: pricePerHour,
        courseName: courseName,
        currencySymbol: currencySymbol,
      );
      await _repository.updatePricing(id, request);
      await fetchPricing();
      return true;
    } catch (e) {
      return false;
    }
  }
}

final pricingNotifierProvider =
    NotifierProvider<PricingNotifier, AsyncValue<PricingModel>>(PricingNotifier.new);
