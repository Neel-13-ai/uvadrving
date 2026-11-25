import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uva_admin_app/core/constants/app_colors.dart';
import 'package:uva_admin_app/core/constants/app_dimens.dart';
import 'package:uva_admin_app/core/widgets/app_button.dart';
import 'package:uva_admin_app/core/widgets/app_card.dart';
import 'package:uva_admin_app/core/widgets/error_state_view.dart';
import 'package:uva_admin_app/core/widgets/shimmer_box.dart';
import 'package:uva_admin_app/core/widgets/status_badge.dart';
import '../models/pricing_model.dart';
import '../providers/pricing_provider.dart';
import 'widgets/edit_pricing_dialog.dart';

class PricingTab extends ConsumerWidget {
  final VoidCallback? onOpenDrawer;
  final VoidCallback? onLogout;

  const PricingTab({
    super.key,
    this.onOpenDrawer,
    this.onLogout,
  });

  String _formatDate(String? rawDate) {
    if (rawDate == null) return 'Never updated';
    try {
      final dateTime = DateTime.parse(rawDate);
      return DateFormat('MMM dd, yyyy • hh:mm a').format(dateTime);
    } catch (_) {
      return rawDate;
    }
  }

  void _openEditDialog(BuildContext context, WidgetRef ref, PricingModel pricing) {
    showDialog(
      context: context,
      builder: (ctx) => EditPricingDialog(
        pricing: pricing,
        onSave: ({
          required int id,
          required double pricePerHour,
          String? courseName,
          String? currencySymbol,
        }) {
          return ref.read(pricingNotifierProvider.notifier).updatePricing(
                id: id,
                pricePerHour: pricePerHour,
                courseName: courseName,
                currencySymbol: currencySymbol,
              );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pricingAsync = ref.watch(pricingNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        leading: onOpenDrawer != null
            ? IconButton(
                icon: const Icon(Icons.menu),
                tooltip: 'Open Menu',
                onPressed: onOpenDrawer,
              )
            : null,
        title: const Text('Course Pricing'),
        actions: [
          if (onLogout != null)
            IconButton(
              icon: const Icon(Icons.power_settings_new_rounded, color: AppColors.primary),
              tooltip: 'Sign Out',
              onPressed: onLogout,
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(pricingNotifierProvider.notifier).fetchPricing(),
        child: pricingAsync.when(
          loading: () => _buildLoadingSkeleton(),
          error: (err, _) => ErrorStateView(
            message: err.toString(),
            onRetry: () => ref.read(pricingNotifierProvider.notifier).fetchPricing(),
          ),
          data: (pricing) => _buildPricingContent(context, ref, pricing),
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return const Padding(
      padding: AppDimens.screenPadding,
      child: Column(
        children: [
          ShimmerBox(width: double.infinity, height: 200, borderRadius: 16),
          SizedBox(height: 16),
          ShimmerBox(width: double.infinity, height: 100, borderRadius: 16),
        ],
      ),
    );
  }

  Widget _buildPricingContent(BuildContext context, WidgetRef ref, PricingModel pricing) {
    return ListView(
      padding: AppDimens.screenPadding,
      children: [
        // Main Pricing Card
        AppCard(
          color: Theme.of(context).cardTheme.color,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      pricing.courseName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  StatusBadge(isActive: pricing.isActive),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hourly Rate',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          pricing.currencySymbol,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          pricing.pricePerHour.toStringAsFixed(2),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 42,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                          ),
                        ),
                        const Text(
                          ' / hour',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.history_rounded, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Text(
                    'Last Updated: ${_formatDate(pricing.updatedAt)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'Edit Pricing',
                icon: Icons.edit_rounded,
                onPressed: () => _openEditDialog(context, ref, pricing),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Info Banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            border: Border.all(color: AppColors.info.withValues(alpha: 0.2)),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, color: AppColors.info, size: 22),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Changes to the course pricing will immediately reflect on the public UVA Driving Course booking page and customer quote calculators.',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
