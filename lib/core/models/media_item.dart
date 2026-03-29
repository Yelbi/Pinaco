import 'package:freezed_annotation/freezed_annotation.dart';
import 'media_type.dart';

part 'media_item.freezed.dart';
part 'media_item.g.dart';

@freezed
class MediaItem with _$MediaItem {
  const factory MediaItem({
    required String id,
    required String filePath,
    required String thumbnailPath,
    required MediaType type,
    required DateTime capturedAt,
    required DateTime importedAt,
    required int fileSizeBytes,
    required int width,
    required int height,
    Duration? videoDuration,
    String? originalFileName,
    String? albumId,
    double? latitude,
    double? longitude,
  }) = _MediaItem;

  factory MediaItem.fromJson(Map<String, dynamic> json) =>
      _$MediaItemFromJson(json);
}
