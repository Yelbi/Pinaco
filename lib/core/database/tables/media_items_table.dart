import 'package:drift/drift.dart';

// DataClassName 'MediaRow' avoids conflict with the Freezed MediaItem model
@DataClassName('MediaRow')
class MediaItems extends Table {
  TextColumn get id => text()();
  TextColumn get filePath => text()();
  TextColumn get thumbnailPath => text()();
  TextColumn get type => text()(); // 'photo' | 'video'
  IntColumn get capturedAt => integer()(); // millisecondsSinceEpoch
  IntColumn get importedAt => integer()();
  IntColumn get fileSizeBytes => integer()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  IntColumn get videoDurationMs => integer().nullable()();
  TextColumn get originalFileName => text().nullable()();
  TextColumn get albumId => text().nullable()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
