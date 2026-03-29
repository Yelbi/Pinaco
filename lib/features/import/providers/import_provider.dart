import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../../core/models/media_type.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/services/file_service.dart';

sealed class ImportState {
  const ImportState();
}

class ImportIdle extends ImportState {
  const ImportIdle();
}

class ImportLoading extends ImportState {
  final int current;
  final int total;
  const ImportLoading({required this.current, required this.total});
}

class ImportDone extends ImportState {
  final int imported;
  final int failed;
  const ImportDone({required this.imported, required this.failed});
}

class ImportError extends ImportState {
  final String message;
  const ImportError(this.message);
}

class ImportNotifier extends StateNotifier<ImportState> {
  final FileService _fileService;
  final dynamic _mediaRepo;

  ImportNotifier(this._fileService, this._mediaRepo)
      : super(const ImportIdle());

  Future<void> importAssets(List<AssetEntity> assets) async {
    state = ImportLoading(current: 0, total: assets.length);
    int imported = 0;
    int failed = 0;

    for (int i = 0; i < assets.length; i++) {
      try {
        final asset = assets[i];
        state = ImportLoading(current: i + 1, total: assets.length);

        final file = await asset.file;
        if (file == null) {
          failed++;
          continue;
        }

        final destPath = await _fileService.copyToPrivateStorage(file.path);
        final width = asset.width;
        final height = asset.height;
        final capturedAt = asset.createDateTime ?? DateTime.now();
        final duration = asset.type == AssetType.video
            ? Duration(seconds: asset.duration)
            : null;

        // Get GPS coordinates safely
        double? latitude;
        double? longitude;
        try {
          final latLng = await asset.latlngAsync();
          latitude = latLng?.latitude;
          longitude = latLng?.longitude;
        } catch (_) {
          // GPS not available — ignore
        }

        final item = await _fileService.buildMediaItem(
          filePath: destPath,
          type: asset.type == AssetType.video
              ? MediaType.video
              : MediaType.photo,
          width: width,
          height: height,
          capturedAt: capturedAt,
          originalFileName: asset.title,
          videoDuration: duration,
          latitude: latitude,
          longitude: longitude,
        );

        await _mediaRepo.add(item);
        imported++;
      } catch (_) {
        failed++;
      }
    }

    state = ImportDone(imported: imported, failed: failed);
  }

  void reset() => state = const ImportIdle();
}

final importProvider =
    StateNotifierProvider<ImportNotifier, ImportState>((ref) {
  return ImportNotifier(
    ref.read(fileServiceProvider),
    ref.read(mediaRepositoryProvider),
  );
});
