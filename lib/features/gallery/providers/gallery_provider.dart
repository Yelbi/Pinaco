import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/media_item.dart';
import '../../../core/providers/repository_providers.dart';
import 'gallery_filter_provider.dart';

final galleryMediaProvider = StreamProvider<List<MediaItem>>((ref) {
  final repo = ref.watch(mediaRepositoryProvider);
  final filter = ref.watch(galleryFilterProvider);

  return repo.watchAllMedia(
    albumId: filter.albumId,
    type: filter.mediaType,
    sortOrder: filter.sortOrder,
  );
});

// Grouped by date for section headers
final groupedGalleryProvider =
    Provider<AsyncValue<Map<String, List<MediaItem>>>>((ref) {
  return ref.watch(galleryMediaProvider).whenData((items) {
    final Map<String, List<MediaItem>> grouped = {};
    for (final item in items) {
      final key = _dateKey(item.capturedAt);
      grouped.putIfAbsent(key, () => []).add(item);
    }
    return grouped;
  });
});

String _dateKey(DateTime date) {
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
