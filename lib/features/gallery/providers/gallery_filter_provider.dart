import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/media_type.dart';
import '../../../core/models/app_settings.dart';

class GalleryFilter {
  final MediaType? mediaType;
  final String? albumId;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final MediaSortOrder sortOrder;

  const GalleryFilter({
    this.mediaType,
    this.albumId,
    this.dateFrom,
    this.dateTo,
    this.sortOrder = MediaSortOrder.capturedAtDesc,
  });

  GalleryFilter copyWith({
    MediaType? mediaType,
    String? albumId,
    DateTime? dateFrom,
    DateTime? dateTo,
    MediaSortOrder? sortOrder,
    bool clearMediaType = false,
    bool clearAlbumId = false,
  }) {
    return GalleryFilter(
      mediaType: clearMediaType ? null : (mediaType ?? this.mediaType),
      albumId: clearAlbumId ? null : (albumId ?? this.albumId),
      dateFrom: dateFrom ?? this.dateFrom,
      dateTo: dateTo ?? this.dateTo,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  bool get hasActiveFilters =>
      mediaType != null || albumId != null || dateFrom != null || dateTo != null;
}

class GalleryFilterNotifier extends StateNotifier<GalleryFilter> {
  GalleryFilterNotifier() : super(const GalleryFilter());

  void setMediaType(MediaType? type) =>
      state = state.copyWith(mediaType: type, clearMediaType: type == null);

  void setAlbum(String? albumId) =>
      state = state.copyWith(albumId: albumId, clearAlbumId: albumId == null);

  void setSortOrder(MediaSortOrder order) =>
      state = state.copyWith(sortOrder: order);

  void reset() => state = const GalleryFilter();
}

final galleryFilterProvider =
    StateNotifierProvider<GalleryFilterNotifier, GalleryFilter>(
  (ref) => GalleryFilterNotifier(),
);
