import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'cache_database.g.dart';

class CachedTracks extends Table {
  TextColumn get itemId => text()();
  TextColumn get libraryId => text()();
  TextColumn get title => text()();
  TextColumn get artist => text()();
  TextColumn get album => text()();
  TextColumn get duration => text()();
  IntColumn get durationSeconds => integer().nullable()();
  IntColumn get bpm => integer().nullable()();
  TextColumn get localAudioUri => text()();
  TextColumn get localArtworkUri => text().nullable()();
  IntColumn get downloadedAtMicros => integer()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {itemId};
}

@DriftDatabase(tables: [CachedTracks])
class CacheDatabase extends _$CacheDatabase {
  CacheDatabase() : super(driftDatabase(name: 'jellyfit_cache'));

  CacheDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;
}
