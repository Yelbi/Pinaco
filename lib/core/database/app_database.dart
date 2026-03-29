import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'tables/media_items_table.dart';
import 'tables/albums_table.dart';
import 'daos/media_dao.dart';
import 'daos/album_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [MediaItems, Albums], daos: [MediaDao, AlbumDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'pinaco.sqlite'));
    return NativeDatabase(file, logStatements: false);
  });
}
