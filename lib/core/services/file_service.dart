import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import '../models/media_item.dart';
import '../models/media_type.dart';
import 'thumbnail_service.dart';

class FileService {
  final ThumbnailService _thumbnailService;
  final _uuid = const Uuid();

  FileService(this._thumbnailService);

  /// Copies a file from [sourcePath] to the app's private media directory.
  /// Returns the new path.
  Future<String> copyToPrivateStorage(String sourcePath) async {
    final mediaDir = await _mediaDirectory();
    final ext = p.extension(sourcePath);
    final id = _uuid.v4();
    final destPath = p.join(mediaDir.path, '$id$ext');
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  /// Saves [bytes] directly to private storage with the given [extension].
  Future<String> saveBytesToPrivateStorage(
      Uint8List bytes, String extension) async {
    final mediaDir = await _mediaDirectory();
    final id = _uuid.v4();
    final destPath = p.join(mediaDir.path, '$id$extension');
    await File(destPath).writeAsBytes(bytes);
    return destPath;
  }

  /// Generates a unique media ID and thumbnail, then returns a [MediaItem].
  Future<MediaItem> buildMediaItem({
    required String filePath,
    required MediaType type,
    required int width,
    required int height,
    DateTime? capturedAt,
    String? originalFileName,
    Duration? videoDuration,
    double? latitude,
    double? longitude,
  }) async {
    final id = _uuid.v4();
    final thumbPath = await _thumbnailService.generateThumbnail(
      sourceFilePath: filePath,
      mediaId: id,
    );
    final stat = await File(filePath).stat();

    return MediaItem(
      id: id,
      filePath: filePath,
      thumbnailPath: thumbPath,
      type: type,
      capturedAt: capturedAt ?? stat.modified,
      importedAt: DateTime.now(),
      fileSizeBytes: stat.size,
      width: width,
      height: height,
      videoDuration: videoDuration,
      originalFileName: originalFileName,
      latitude: latitude,
      longitude: longitude,
    );
  }

  /// Saves edited image bytes as a new MediaItem (non-destructive).
  Future<MediaItem> saveEditedImage({
    required Uint8List bytes,
    required int width,
    required int height,
    String? originalFileName,
  }) async {
    final filePath = await saveBytesToPrivateStorage(bytes, '.jpg');
    return buildMediaItem(
      filePath: filePath,
      type: MediaType.photo,
      width: width,
      height: height,
      capturedAt: DateTime.now(),
      originalFileName: originalFileName != null
          ? 'editado_$originalFileName'
          : 'editado.jpg',
    );
  }

  /// Deletes the media file and its thumbnail from private storage.
  Future<void> deleteMediaFiles(MediaItem item) async {
    final file = File(item.filePath);
    if (await file.exists()) await file.delete();
    await _thumbnailService.deleteThumbnail(item.id);
  }

  Future<Directory> getPrivateDir() async {
    return getApplicationDocumentsDirectory();
  }

  Future<Directory> _mediaDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final mediaDir = Directory(p.join(appDir.path, 'media'));
    if (!await mediaDir.exists()) {
      await mediaDir.create(recursive: true);
    }
    return mediaDir;
  }
}
