import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uva_admin_app/core/network/app_exceptions.dart';
import 'package:uva_admin_app/core/network/result.dart';
import 'package:uva_admin_app/features/auth/providers/auth_provider.dart';
import '../data/gallery_repository.dart';
import '../models/gallery_model.dart';

final galleryRepositoryProvider = Provider<GalleryRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return GalleryRepository(apiClient);
});

class GalleryNotifier extends AsyncNotifier<List<GalleryItem>> {
  GalleryRepository get _repository => ref.read(galleryRepositoryProvider);

  Future<List<GalleryItem>> _fetchGallery() async {
    final items = await _repository.getAdminGallery();
    items.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return items;
  }

  @override
  FutureOr<List<GalleryItem>> build() async {
    return _fetchGallery();
  }

  Future<void> fetchGallery() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchGallery());
  }

  Future<Result<void, AppException>> uploadItem({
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
      return const Success(null);
    } catch (e) {
      final appEx = e is AppException ? e : AppException(e.toString());
      return Failure(appEx);
    }
  }

  // NOTE: Backend does not expose update or delete endpoints for Gallery.
  // Only GET (list) and POST (create with file) are available.
}

final galleryNotifierProvider =
    AsyncNotifierProvider<GalleryNotifier, List<GalleryItem>>(GalleryNotifier.new);
