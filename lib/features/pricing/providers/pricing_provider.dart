import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uva_admin_app/core/network/app_exceptions.dart';
import 'package:uva_admin_app/core/network/result.dart';
import 'package:uva_admin_app/features/auth/providers/auth_provider.dart';
import '../data/pricing_repository.dart';
import '../models/pricing_model.dart';

final pricingRepositoryProvider = Provider<PricingRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return PricingRepository(apiClient);
});

class PricingNotifier extends AsyncNotifier<PricingModel> {
  PricingRepository get _repository => ref.read(pricingRepositoryProvider);

  @override
  FutureOr<PricingModel> build() async {
    return _repository.getPricing();
  }

  Future<void> fetchPricing() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.getPricing());
  }

  Future<Result<PricingModel, AppException>> updatePricing({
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
      final updated = await _repository.getPricing();
      state = AsyncValue.data(updated);
      return Success(updated);
    } catch (e) {
      final appEx = e is AppException ? e : AppException(e.toString());
      return Failure(appEx);
    }
  }
}

final pricingNotifierProvider =
    AsyncNotifierProvider<PricingNotifier, PricingModel>(PricingNotifier.new);
