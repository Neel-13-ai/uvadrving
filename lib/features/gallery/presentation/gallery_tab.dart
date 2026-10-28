import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uva_admin_app/core/constants/app_colors.dart';
import 'package:uva_admin_app/core/constants/app_dimens.dart';
import 'package:uva_admin_app/core/widgets/app_card.dart';
import 'package:uva_admin_app/core/widgets/cached_image_view.dart';
import 'package:uva_admin_app/core/widgets/confirmation_dialog.dart';
import 'package:uva_admin_app/core/widgets/empty_state_view.dart';
import 'package:uva_admin_app/core/widgets/error_state_view.dart';
import 'package:uva_admin_app/core/widgets/shimmer_box.dart';
import 'package:uva_admin_app/core/widgets/status_badge.dart';
import '../models/gallery_model.dart';
import '../providers/gallery_provider.dart';
import 'widgets/add_gallery_sheet.dart';
import 'widgets/edit_gallery_sheet.dart';

enum GalleryFilter { all, active, inactive }

class GalleryTab extends ConsumerStatefulWidget {
  const GalleryTab({super.key});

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

  void _openEditSheet(GalleryItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => EditGallerySheet(
        item: item,
        onSave: ({
          required int id,
          String? title,
          String? description,
          required bool isActive,
          required int displayOrder,
        }) {
          return ref.read(galleryNotifierProvider.notifier).updateItem(
                id: id,
                title: title,
                description: description,
                isActive: isActive,
                displayOrder: displayOrder,
              );
        },
      ),
    );
  }

  Future<void> _handleDelete(GalleryItem item) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Delete Photo',
      message: 'Are you sure you want to permanently delete "${item.title ?? 'this image'}"? This action cannot be undone.',
      confirmText: 'Delete',
      isDestructive: true,
    );

    if (confirmed) {
      final success = await ref.read(galleryNotifierProvider.notifier).deleteItem(item.galleryId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Photo deleted successfully' : 'Failed to delete photo'),
            backgroundColor: success ? AppColors.success : AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final galleryAsync = ref.watch(galleryNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gallery Management'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_a_photo_rounded),
        label: const Text('Add Photo'),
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
                  title: 'No Photos Found',
                  message: _currentFilter == GalleryFilter.all
                      ? 'No gallery photos have been uploaded yet.'
                      : 'No photos match the selected filter.',
                  icon: Icons.photo_library_outlined,
                  actionText: _currentFilter == GalleryFilter.all ? 'Upload Photo' : null,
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
                          item.title ?? 'Untitled Photo',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      StatusBadge(
                        isActive: item.isActive,
                        onToggle: () {
                          ref.read(galleryNotifierProvider.notifier).toggleActiveStatus(item);
                        },
                      ),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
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
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => _openEditSheet(item),
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => _handleDelete(item),
                          ),
                        ],
                      ),
                    ],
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
