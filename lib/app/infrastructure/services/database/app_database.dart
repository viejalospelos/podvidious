import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Ajustes como pares clave-valor.
class SettingsEntries extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {name};
}

/// La cola, en orden. El vídeo y su audio van como JSON.
class QueueEntries extends Table {
  TextColumn get videoId => text()();
  IntColumn get position => integer()();
  TextColumn get data => text()();

  @override
  Set<Column<Object>> get primaryKey => {videoId};
}

/// Vídeos sin formato de solo audio.
class NoAudioEntries extends Table {
  TextColumn get videoId => text()();

  @override
  Set<Column<Object>> get primaryKey => {videoId};
}

@DriftDatabase(tables: [SettingsEntries, QueueEntries, NoAudioEntries])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'podvidious'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(queueEntries);
        await migrator.createTable(noAudioEntries);
      }
    },
  );
}
