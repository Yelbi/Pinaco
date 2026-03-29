import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/media_repository.dart';
import '../repositories/album_repository.dart';
import '../services/file_service.dart';
import '../services/thumbnail_service.dart';
import '../services/permission_service.dart';
import 'database_provider.dart';

final thumbnailServiceProvider = Provider<ThumbnailService>(
  (ref) => ThumbnailService(),
);

final fileServiceProvider = Provider<FileService>(
  (ref) => FileService(ref.read(thumbnailServiceProvider)),
);

final permissionServiceProvider = Provider<PermissionService>(
  (ref) => PermissionService(),
);

final mediaRepositoryProvider = Provider<MediaRepository>((ref) {
  final db = ref.read(appDatabaseProvider);
  final fileService = ref.read(fileServiceProvider);
  return MediaRepository(db.mediaDao, fileService);
});

final albumRepositoryProvider = Provider<AlbumRepository>((ref) {
  final db = ref.read(appDatabaseProvider);
  return AlbumRepository(db.albumDao, db.mediaDao);
});
