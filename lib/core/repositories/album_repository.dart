import 'package:uuid/uuid.dart';
import '../database/daos/album_dao.dart';
import '../database/daos/media_dao.dart';
import '../models/album.dart';

class AlbumRepository {
  final AlbumDao _albumDao;
  final MediaDao _mediaDao;
  final _uuid = const Uuid();

  AlbumRepository(this._albumDao, this._mediaDao);

  Stream<List<Album>> watchAllAlbums() => _albumDao.watchAllAlbums();

  Future<Album?> getById(String id) => _albumDao.getAlbumById(id);

  Future<Album> create(String name) async {
    final album = Album(
      id: _uuid.v4(),
      name: name,
      createdAt: DateTime.now(),
    );
    await _albumDao.insertAlbum(album);
    return album;
  }

  Future<void> rename(String id, String newName) async {
    final album = await _albumDao.getAlbumById(id);
    if (album == null) return;
    await _albumDao.updateAlbum(album.copyWith(name: newName));
  }

  Future<void> delete(String id, {bool deleteMedia = false}) async {
    if (deleteMedia) {
      // Media deletion is handled by MediaRepository — just unset albumId
      await _mediaDao.updateMediaAlbum(id, null);
    } else {
      await _mediaDao.updateMediaAlbum(id, null);
    }
    await _albumDao.deleteAlbum(id);
  }

  Future<void> addMedia(String mediaId, String albumId) async {
    await _mediaDao.updateMediaAlbum(mediaId, albumId);
    await _refreshCount(albumId);
  }

  Future<void> removeMedia(String mediaId, String albumId) async {
    await _mediaDao.updateMediaAlbum(mediaId, null);
    await _refreshCount(albumId);
  }

  Future<void> setCover(String albumId, String? coverMediaId) =>
      _albumDao.updateAlbumCover(albumId, coverMediaId);

  Future<void> _refreshCount(String albumId) async {
    final count = await _mediaDao.countMediaInAlbum(albumId);
    await _albumDao.updateAlbumCount(albumId, count);
  }
}
