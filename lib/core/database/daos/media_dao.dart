import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/media_items_table.dart';
import '../../models/media_item.dart';
import '../../models/media_type.dart';
import '../../models/app_settings.dart';

part 'media_dao.g.dart';

@DriftAccessor(tables: [MediaItems])
class MediaDao extends DatabaseAccessor<AppDatabase> with _$MediaDaoMixin {
  MediaDao(super.db);

  Stream<List<MediaItem>> watchAllMedia({
    String? albumId,
    MediaType? type,
    MediaSortOrder sortOrder = MediaSortOrder.capturedAtDesc,
  }) {
    final query = select(mediaItems);

    query.where((tbl) {
      final conditions = <Expression<bool>>[];

      if (albumId != null) {
        conditions.add(tbl.albumId.equals(albumId));
      }
      if (type != null) {
        conditions.add(tbl.type.equals(type.name));
      }

      if (conditions.isEmpty) return const Constant(true);
      return conditions.reduce((a, b) => a & b);
    });

    switch (sortOrder) {
      case MediaSortOrder.capturedAtDesc:
        query.orderBy([(tbl) => OrderingTerm.desc(tbl.capturedAt)]);
      case MediaSortOrder.capturedAtAsc:
        query.orderBy([(tbl) => OrderingTerm.asc(tbl.capturedAt)]);
      case MediaSortOrder.importedAtDesc:
        query.orderBy([(tbl) => OrderingTerm.desc(tbl.importedAt)]);
    }

    return query.watch().map((rows) => rows.map(_rowToModel).toList());
  }

  Future<List<MediaItem>> searchMedia({
    String? query,
    MediaType? type,
    DateTime? dateFrom,
    DateTime? dateTo,
    String? albumId,
  }) async {
    final stmt = select(mediaItems);

    stmt.where((tbl) {
      final conditions = <Expression<bool>>[];

      if (query != null && query.isNotEmpty) {
        conditions.add(tbl.originalFileName.like('%$query%'));
      }
      if (type != null) {
        conditions.add(tbl.type.equals(type.name));
      }
      if (dateFrom != null) {
        conditions.add(
          tbl.capturedAt.isBiggerOrEqualValue(dateFrom.millisecondsSinceEpoch),
        );
      }
      if (dateTo != null) {
        conditions.add(
          tbl.capturedAt.isSmallerOrEqualValue(dateTo.millisecondsSinceEpoch),
        );
      }
      if (albumId != null) {
        conditions.add(tbl.albumId.equals(albumId));
      }

      if (conditions.isEmpty) return const Constant(true);
      return conditions.reduce((a, b) => a & b);
    });

    stmt.orderBy([(tbl) => OrderingTerm.desc(tbl.capturedAt)]);
    final rows = await stmt.get();
    return rows.map(_rowToModel).toList();
  }

  Future<MediaItem?> getMediaById(String id) async {
    final row = await (select(mediaItems)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row != null ? _rowToModel(row) : null;
  }

  Future<void> insertMedia(MediaItem item) async {
    await into(mediaItems).insert(_modelToCompanion(item));
  }

  Future<void> deleteMedia(String id) async {
    await (delete(mediaItems)..where((t) => t.id.equals(id))).go();
  }

  Future<void> updateMediaAlbum(String mediaId, String? albumId) async {
    await (update(mediaItems)..where((t) => t.id.equals(mediaId))).write(
      MediaItemsCompanion(albumId: Value(albumId)),
    );
  }

  Future<int> countMediaInAlbum(String albumId) async {
    final count = countAll(filter: mediaItems.albumId.equals(albumId));
    final result =
        await (selectOnly(mediaItems)..addColumns([count])).getSingle();
    return result.read(count) ?? 0;
  }

  // MediaRow is the Drift-generated row class (@DataClassName('MediaRow'))
  MediaItem _rowToModel(MediaRow row) {
    return MediaItem(
      id: row.id,
      filePath: row.filePath,
      thumbnailPath: row.thumbnailPath,
      type: MediaType.fromString(row.type),
      capturedAt: DateTime.fromMillisecondsSinceEpoch(row.capturedAt),
      importedAt: DateTime.fromMillisecondsSinceEpoch(row.importedAt),
      fileSizeBytes: row.fileSizeBytes,
      width: row.width,
      height: row.height,
      videoDuration: row.videoDurationMs != null
          ? Duration(milliseconds: row.videoDurationMs!)
          : null,
      originalFileName: row.originalFileName,
      albumId: row.albumId,
      latitude: row.latitude,
      longitude: row.longitude,
    );
  }

  MediaItemsCompanion _modelToCompanion(MediaItem item) {
    return MediaItemsCompanion(
      id: Value(item.id),
      filePath: Value(item.filePath),
      thumbnailPath: Value(item.thumbnailPath),
      type: Value(item.type.name),
      capturedAt: Value(item.capturedAt.millisecondsSinceEpoch),
      importedAt: Value(item.importedAt.millisecondsSinceEpoch),
      fileSizeBytes: Value(item.fileSizeBytes),
      width: Value(item.width),
      height: Value(item.height),
      videoDurationMs: Value(item.videoDuration?.inMilliseconds),
      originalFileName: Value(item.originalFileName),
      albumId: Value(item.albumId),
      latitude: Value(item.latitude),
      longitude: Value(item.longitude),
    );
  }
}
