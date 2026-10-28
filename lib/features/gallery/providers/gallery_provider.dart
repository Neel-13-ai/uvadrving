import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uva_admin_app/features/auth/providers/auth_provider.dart';
import '../data/gallery_repository.dart';
import '../models/gallery_model.dart';

final galleryRepositoryProvider = Provider<GalleryRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return GalleryRepository(apiClient);
});

class GalleryNotifier extends Notifier<AsyncValue<List<GalleryItem>>> {
  @override
  AsyncValue<List<GalleryItem>> build() {
    Future.microtask(() => fetchGallery());
    return const AsyncValue.loading();
  }

  GalleryRepository get _repository => ref.read(galleryRepositoryProvider);

  Future<void> fetchGallery() async {
    state = const AsyncValue.loading();
    try {
      final items = await _repository.getAdminGallery();
      items.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> uploadItem({
    required String title,
    required String description,
    required int displayOrder,
    required String imagePath,
  }) async {
    try {
      await _repository.uploadGalleryItem(
        title: title,
        description: description,
        displayOrder: displayOrder,
        imagePath: imagePath,
      );
      await fetchGallery();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateItem({
    required int id,
    String? title,
    String? description,
    required bool isActive,
    required int displayOrder,
  }) async {
    try {
      final request = GalleryUpdateRequest(
        title: title,
        description: description,
        isActive: isActive,
        displayOrder: displayOrder,
      );
      await _repository.updateGalleryItem(id, request);
      await fetchGallery();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> toggleActiveStatus(GalleryItem item) async {
    try {
      final request = GalleryUpdateRequest(
        title: item.title,
        description: item.description,
        isActive: !item.isActive,
        displayOrder: item.displayOrder,
      );
      await _repository.updateGalleryItem(item.galleryId, request);

      state.whenData((items) {
        final updatedList = items.map((i) {
          if (i.galleryId == item.galleryId) {
            return i.copyWith(isActive: !item.isActive);
          }
          return i;
        }).toList();
        state = AsyncValue.data(updatedList);
      });
      return true;
    } catch (e) {
      await fetchGallery();
      return false;
    }
  }

  Future<bool> deleteItem(int id) async {
    try {
      await _repository.deleteGalleryItem(id);
      state.whenData((items) {
        state = AsyncValue.data(items.where((i) => i.galleryId != id).toList());
      });
      return true;
    } catch (e) {
      return false;
    }
  }
}

final galleryNotifierProvider =
    NotifierProvider<GalleryNotifier, AsyncValue<List<GalleryItem>>>(GalleryNotifier.new);
