import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uva_admin_app/core/constants/app_colors.dart';
import 'package:uva_admin_app/core/constants/app_dimens.dart';
import 'package:uva_admin_app/core/widgets/app_card.dart';
import 'package:uva_admin_app/core/widgets/cached_image_view.dart';
import 'package:uva_admin_app/core/widgets/empty_state_view.dart';
import 'package:uva_admin_app/core/widgets/error_state_view.dart';
import 'package:uva_admin_app/core/widgets/shimmer_box.dart';
import 'package:uva_admin_app/core/widgets/status_badge.dart';
import '../models/gallery_model.dart';
import '../providers/gallery_provider.dart';
import 'widgets/add_gallery_sheet.dart';

enum GalleryFilter { all, active, inactive }

class GalleryTab extends ConsumerStatefulWidget {
  final VoidCallback? onOpenDrawer;
  final VoidCallback? onLogout;

  const GalleryTab({
    super.key,
    this.onOpenDrawer,
    this.onLogout,
  });

  @override
  ConsumerState<GalleryTab> createState() => _GalleryTabState();
}

class _GalleryTabState extends ConsumerState<GalleryTab> {
  GalleryFilter _currentFilter = GalleryFilter.all;

  void _openAddSheet() {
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
  }

  @override
  Widget build(BuildContext context) {
    final galleryAsync = ref.watch(galleryNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        leading: widget.onOpenDrawer != null
            ? IconButton(
                icon: const Icon(Icons.menu),
                tooltip: 'Open Menu',
                onPressed: widget.onOpenDrawer,
              )
            : null,
        title: const Text('Gallery Management'),
        actions: [
          if (widget.onLogout != null)
            IconButton(
              icon: const Icon(Icons.power_settings_new_rounded, color: AppColors.primary),
              tooltip: 'Sign Out',
              onPressed: widget.onLogout,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_photo_alternate_rounded),
        label: const Text('Add Gallery'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(galleryNotifierProvider.notifier).fetchGallery(),
        child: galleryAsync.when(
          loading: () => _buildLoadingSkeleton(),
          error: (err, _) => ErrorStateView(
            message: err.toString(),
            onRetry: () => ref.read(galleryNotifierProvider.notifier).fetchGallery(),
          ),
          data: (items) => _buildContent(items),
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return ListView.builder(
      padding: AppDimens.screenPadding,
      itemCount: 4,
      itemBuilder: (context, index) => const Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: ShimmerBox(width: double.infinity, height: 110, borderRadius: 16),
      ),
    );
  }

  Widget _buildContent(List<GalleryItem> allItems) {
    final filteredItems = allItems.where((item) {
      if (_currentFilter == GalleryFilter.active) return item.isActive;
      if (_currentFilter == GalleryFilter.inactive) return !item.isActive;
      return true;
    }).toList();

    return Column(
      children: [
        // Filter Chips Row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              FilterChip(
                label: Text('All (${allItems.length})'),
                selected: _currentFilter == GalleryFilter.all,
                onSelected: (_) => setState(() => _currentFilter = GalleryFilter.all),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text('Active (${allItems.where((i) => i.isActive).length})'),
                selected: _currentFilter == GalleryFilter.active,
                onSelected: (_) => setState(() => _currentFilter = GalleryFilter.active),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text('Inactive (${allItems.where((i) => !i.isActive).length})'),
                selected: _currentFilter == GalleryFilter.inactive,
                onSelected: (_) => setState(() => _currentFilter = GalleryFilter.inactive),
              ),
            ],
          ),
        ),

        // List of items
        Expanded(
          child: filteredItems.isEmpty
              ? EmptyStateView(
                  title: 'No Gallery Items',
                  message: _currentFilter == GalleryFilter.all
                      ? 'No gallery items have been added yet.'
                      : 'No items match the selected filter.',
                  icon: Icons.photo_library_outlined,
                  actionText: _currentFilter == GalleryFilter.all ? 'Add Gallery' : null,
                  onAction: _currentFilter == GalleryFilter.all ? _openAddSheet : null,
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    return _buildGalleryCard(item);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildGalleryCard(GalleryItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail
            CachedImageView(
              imageUrl: item.imageUrl,
              width: 90,
              height: 90,
              borderRadius: AppDimens.radiusMd,
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title ?? 'Untitled',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      StatusBadge(isActive: item.isActive),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (item.description != null && item.description!.isNotEmpty)
                    Text(
                      item.description!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondaryLight,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Order: ${item.displayOrder}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
