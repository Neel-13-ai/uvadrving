import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uva_admin_app/core/constants/app_colors.dart';
import 'package:uva_admin_app/core/constants/app_dimens.dart';
import 'package:uva_admin_app/core/widgets/app_card.dart';
import 'package:uva_admin_app/core/widgets/cached_image_view.dart';
import 'package:uva_admin_app/features/auth/providers/auth_provider.dart';
import 'package:uva_admin_app/features/gallery/presentation/widgets/add_gallery_sheet.dart';
import 'package:uva_admin_app/features/gallery/providers/gallery_provider.dart';
import 'package:uva_admin_app/features/pricing/presentation/widgets/edit_pricing_dialog.dart';
import 'package:uva_admin_app/features/pricing/providers/pricing_provider.dart';
import 'package:uva_admin_app/features/students/presentation/widgets/student_form_sheet.dart';
import 'package:uva_admin_app/features/students/providers/student_provider.dart';
import 'widgets/stat_summary_card.dart';

class DashboardOverviewTab extends ConsumerWidget {
  final void Function(int tabIndex) onNavigateTab;
  final VoidCallback? onOpenDrawer;
  final VoidCallback? onLogout;

  const DashboardOverviewTab({
    super.key,
    required this.onNavigateTab,
    this.onOpenDrawer,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final pricingAsync = ref.watch(pricingNotifierProvider);
    final galleryAsync = ref.watch(galleryNotifierProvider);
    final studentsAsync = ref.watch(studentNotifierProvider);

    final adminName = authState.user?.fullName ?? authState.user?.userName ?? 'Admin';

    return Scaffold(
      appBar: AppBar(
        leading: onOpenDrawer != null
            ? IconButton(
                icon: const Icon(Icons.menu),
                tooltip: 'Open Menu',
                onPressed: onOpenDrawer,
              )
            : null,
        title: const Text('Admin Dashboard'),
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
        onRefresh: () async {
          await ref.read(pricingNotifierProvider.notifier).fetchPricing();
          await ref.read(galleryNotifierProvider.notifier).fetchGallery();
          await ref.read(studentNotifierProvider.notifier).fetchStudents();
        },
        child: ListView(
          padding: AppDimens.screenPadding,
          children: [
            // Welcome Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryDark, AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Welcome back,',
                              style: TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                            Text(
                              adminName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'UVA Driving Course Management Console',
                    style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Statistics Grid
            Text(
              'Quick Overview',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.05,
              children: [
                // Pricing
                pricingAsync.when(
                  loading: () => const StatSummaryCard(
                    title: 'Course Rate',
                    value: '...',
                    icon: Icons.attach_money_rounded,
                    color: AppColors.primary,
                  ),
                  error: (err, stack) => const StatSummaryCard(
                    title: 'Course Rate',
                    value: 'Error',
                    icon: Icons.attach_money_rounded,
                    color: AppColors.error,
                  ),
                  data: (pricing) => StatSummaryCard(
                    title: 'Course Rate',
                    value: '${pricing.currencySymbol}${pricing.pricePerHour.toStringAsFixed(0)}',
                    subtitle: 'Per hour / session',
                    icon: Icons.attach_money_rounded,
                    color: AppColors.primary,
                    onTap: () => onNavigateTab(1),
                  ),
                ),

                // Gallery
                galleryAsync.when(
                  loading: () => const StatSummaryCard(
                    title: 'Gallery Photos',
                    value: '...',
                    icon: Icons.photo_library_outlined,
                    color: AppColors.accent,
                  ),
                  error: (err, stack) => const StatSummaryCard(
                    title: 'Gallery Photos',
                    value: 'Error',
                    icon: Icons.photo_library_outlined,
                    color: AppColors.error,
                  ),
                  data: (items) => StatSummaryCard(
                    title: 'Gallery Photos',
                    value: '${items.length}',
                    subtitle: '${items.where((i) => i.isActive).length} active on web',
                    icon: Icons.photo_library_outlined,
                    color: AppColors.accent,
                    onTap: () => onNavigateTab(2),
                  ),
                ),

                // Students
                studentsAsync.when(
                  loading: () => const StatSummaryCard(
                    title: 'Student Reviews',
                    value: '...',
                    icon: Icons.school_outlined,
                    color: AppColors.success,
                  ),
                  error: (err, stack) => const StatSummaryCard(
                    title: 'Student Reviews',
                    value: 'Error',
                    icon: Icons.school_outlined,
                    color: AppColors.error,
                  ),
                  data: (items) => StatSummaryCard(
                    title: 'Student Reviews',
                    value: '${items.length}',
                    subtitle: '${items.where((i) => i.isActive).length} active on web',
                    icon: Icons.school_outlined,
                    color: AppColors.success,
                    onTap: () => onNavigateTab(3),
                  ),
                ),

                // Active Students Status
                studentsAsync.when(
                  loading: () => const StatSummaryCard(
                    title: 'Active Profiles',
                    value: '...',
                    icon: Icons.verified_user_outlined,
                    color: Colors.teal,
                  ),
                  error: (_, _) => const StatSummaryCard(
                    title: 'Active Profiles',
                    value: '-',
                    icon: Icons.verified_user_outlined,
                    color: AppColors.error,
                  ),
                  data: (items) {
                    final activeCount = items.where((i) => i.isActive).length;
                    return StatSummaryCard(
                      title: 'Active Profiles',
                      value: '$activeCount',
                      subtitle: 'Published publicly',
                      icon: Icons.verified_user_outlined,
                      color: Colors.teal,
                      onTap: () => onNavigateTab(3),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Quick Actions Section
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    context,
                    label: 'Add Photo',
                    icon: Icons.add_a_photo_outlined,
                    color: AppColors.accent,
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (ctx) => AddGallerySheet(
                          onUpload: ({
                            required String title,
                            required String description,
                            required int displayOrder,
                            required String imagePath,
                          }) {
                            return ref.read(galleryNotifierProvider.notifier).uploadItem(
                                  title: title,
                                  description: description,
                                  displayOrder: displayOrder,
                                  imagePath: imagePath,
                                );
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildActionButton(
                    context,
                    label: 'Add Student',
                    icon: Icons.person_add_outlined,
                    color: AppColors.success,
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (ctx) => StudentFormSheet(
                          onSave: ({
                            int? id,
                            required String studentName,
                            required String description,
                            required int displayOrder,
                            bool isActive = true,
                            String? photoPath,
                          }) {
                            return ref.read(studentNotifierProvider.notifier).createStudent(
                                  studentName: studentName,
                                  description: description,
                                  displayOrder: displayOrder,
                                  photoPath: photoPath,
                                );
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildActionButton(
                    context,
                    label: 'Edit Price',
                    icon: Icons.edit_note_rounded,
                    color: AppColors.primary,
                    onTap: () {
                      pricingAsync.whenData((pricing) {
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
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Recent Gallery Preview
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Gallery Uploads',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () => onNavigateTab(2),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            galleryAsync.when(
              loading: () => const SizedBox(height: 100, child: Center(child: CircularProgressIndicator())),
              error: (err, stack) => const SizedBox(),
              data: (items) {
                if (items.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('No gallery images uploaded yet.', style: TextStyle(color: AppColors.textSecondaryLight)),
                  );
                }
                return SizedBox(
                  height: 110,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: items.take(6).length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CachedImageView(
                              imageUrl: item.imageUrl,
                              width: 80,
                              height: 80,
                              borderRadius: AppDimens.radiusMd,
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              width: 80,
                              child: Text(
                                item.title ?? 'Untitled',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
