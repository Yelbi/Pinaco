import '../database/daos/media_dao.dart';
import '../models/media_item.dart';
import '../models/media_type.dart';
import '../models/app_settings.dart';
import '../services/file_service.dart';

class MediaRepository {
  final MediaDao _mediaDao;
  final FileService _fileService;

  MediaRepository(this._mediaDao, this._fileService);

  Stream<List<MediaItem>> watchAllMedia({
    String? albumId,
    MediaType? type,
    MediaSortOrder sortOrder = MediaSortOrder.capturedAtDesc,
  }) =>
      _mediaDao.watchAllMedia(
        albumId: albumId,
        type: type,
        sortOrder: sortOrder,
      );

  Future<List<MediaItem>> searchMedia({
    String? query,
    MediaType? type,
    DateTime? dateFrom,
    DateTime? dateTo,
    String? albumId,
  }) =>
      _mediaDao.searchMedia(
        query: query,
        type: type,
        dateFrom: dateFrom,
        dateTo: dateTo,
        albumId: albumId,
      );

  Future<MediaItem?> getById(String id) => _mediaDao.getMediaById(id);

  Future<void> add(MediaItem item) => _mediaDao.insertMedia(item);

  Future<void> delete(MediaItem item) async {
    await _mediaDao.deleteMedia(item.id);
    await _fileService.deleteMediaFiles(item);
  }

  Future<void> moveToAlbum(String mediaId, String? albumId) =>
      _mediaDao.updateMediaAlbum(mediaId, albumId);

  Future<int> countInAlbum(String albumId) =>
      _mediaDao.countMediaInAlbum(albumId);
}
