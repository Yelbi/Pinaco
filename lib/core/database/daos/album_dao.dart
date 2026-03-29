import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/albums_table.dart';
import '../../models/album.dart';

part 'album_dao.g.dart';

@DriftAccessor(tables: [Albums])
class AlbumDao extends DatabaseAccessor<AppDatabase> with _$AlbumDaoMixin {
  AlbumDao(super.db);

  Stream<List<Album>> watchAllAlbums() {
    return (select(albums)
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)]))
        .watch()
        .map((rows) => rows.map(_rowToModel).toList());
  }

  Future<Album?> getAlbumById(String id) async {
    final row =
        await (select(albums)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row != null ? _rowToModel(row) : null;
  }

  Future<void> insertAlbum(Album album) async {
    await into(albums).insert(_modelToCompanion(album));
  }

  Future<void> updateAlbum(Album album) async {
    await (update(albums)..where((t) => t.id.equals(album.id)))
        .write(_modelToCompanion(album));
  }

  Future<void> deleteAlbum(String id) async {
    await (delete(albums)..where((t) => t.id.equals(id))).go();
  }

  Future<void> updateAlbumCount(String albumId, int count) async {
    await (update(albums)..where((t) => t.id.equals(albumId))).write(
      AlbumsCompanion(mediaCount: Value(count)),
    );
  }

  Future<void> updateAlbumCover(String albumId, String? coverMediaId) async {
    await (update(albums)..where((t) => t.id.equals(albumId))).write(
      AlbumsCompanion(coverMediaId: Value(coverMediaId)),
    );
  }

  // AlbumRow is the Drift-generated row class (@DataClassName('AlbumRow'))
  Album _rowToModel(AlbumRow row) {
    return Album(
      id: row.id,
      name: row.name,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
      coverMediaId: row.coverMediaId,
      mediaCount: row.mediaCount,
    );
  }

  AlbumsCompanion _modelToCompanion(Album album) {
    return AlbumsCompanion(
      id: Value(album.id),
      name: Value(album.name),
      createdAt: Value(album.createdAt.millisecondsSinceEpoch),
      coverMediaId: Value(album.coverMediaId),
      mediaCount: Value(album.mediaCount),
    );
  }
}
