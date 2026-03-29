import 'package:drift/drift.dart';

// DataClassName 'AlbumRow' avoids conflict with the Freezed Album model
@DataClassName('AlbumRow')
class Albums extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get createdAt => integer()(); // millisecondsSinceEpoch
  TextColumn get coverMediaId => text().nullable()();
  IntColumn get mediaCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
