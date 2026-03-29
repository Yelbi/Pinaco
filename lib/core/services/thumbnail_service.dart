import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class ThumbnailService {
  static const int _thumbnailSize = 300;
  static const int _thumbnailQuality = 80;

  Future<String> generateThumbnail({
    required String sourceFilePath,
    required String mediaId,
  }) async {
    final thumbDir = await _thumbnailDirectory();
    final thumbPath = p.join(thumbDir.path, '$mediaId.jpg');

    final result = await FlutterImageCompress.compressAndGetFile(
      sourceFilePath,
      thumbPath,
      minWidth: _thumbnailSize,
      minHeight: _thumbnailSize,
      quality: _thumbnailQuality,
      format: CompressFormat.jpeg,
    );

    if (result == null) {
      throw Exception('Failed to generate thumbnail for $sourceFilePath');
    }

    return result.path;
  }

  Future<String> generateThumbnailFromBytes({
    required Uint8List bytes,
    required String mediaId,
  }) async {
    final thumbDir = await _thumbnailDirectory();
    final thumbPath = p.join(thumbDir.path, '$mediaId.jpg');

    final result = await FlutterImageCompress.compressWithList(
      bytes,
      minWidth: _thumbnailSize,
      minHeight: _thumbnailSize,
      quality: _thumbnailQuality,
      format: CompressFormat.jpeg,
    );

    final file = File(thumbPath);
    await file.writeAsBytes(result);
    return thumbPath;
  }

  Future<void> deleteThumbnail(String mediaId) async {
    final thumbDir = await _thumbnailDirectory();
    final thumbFile = File(p.join(thumbDir.path, '$mediaId.jpg'));
    if (await thumbFile.exists()) {
      await thumbFile.delete();
    }
  }

  Future<Directory> _thumbnailDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final thumbDir = Directory(p.join(appDir.path, 'thumbnails'));
    if (!await thumbDir.exists()) {
      await thumbDir.create(recursive: true);
    }
    return thumbDir;
  }
}
