import 'dart:ffi';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/queue_item.dart';
import 'package:podvidious/app/infrastructure/gateways_imp/audio_files_impl.dart';
import 'package:podvidious/app/infrastructure/gateways_imp/queue_repository_impl.dart';
import 'package:podvidious/app/infrastructure/gateways_imp/settings_repository_impl.dart';
import 'package:podvidious/app/infrastructure/services/database/app_database.dart';
import 'package:sqlite3/open.dart';

import 'fakes.dart';

void main() {
  open.overrideFor(
    OperatingSystem.linux,
    () => DynamicLibrary.open('libsqlite3.so.0'),
  );

  test('guarda la cola en orden, con su audio y sus fallos', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = QueueRepositoryImpl(database);

    await repository.save([
      QueueItem(
        video('b', published: DateTime(2026, 3), views: 7),
        audio: audioFile('b'),
      ),
      QueueItem(video('a'), failure: const Failure(FailureCode.noAudio)),
    ]);
    await repository.saveNoAudio({'a'});
    final items = await repository.load();

    expect(items.map((i) => i.id), ['b', 'a']);
    expect(items.first.audio!.path, '/audio/b.m4a');
    expect(items.first.video.published, DateTime(2026, 3));
    expect(items.first.video.views, 7);
    expect(items.last.failure!.code, FailureCode.noAudio);
    expect(await repository.noAudio(), {'a'});
  });

  test('actualiza una base de datos de la versión anterior', () async {
    final database = AppDatabase(
      NativeDatabase.memory(
        setup: (db) {
          db.execute(
            'CREATE TABLE settings_entries '
            '(name TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL)',
          );
          db.execute(
            "INSERT INTO settings_entries VALUES "
            "('instanceUrl', 'http://casa')",
          );
          db.execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(database.close);

    expect(await QueueRepositoryImpl(database).load(), isEmpty);
    expect(
      (await SettingsRepositoryImpl(database).load()).instanceUrl,
      'http://casa',
    );
  });

  test('borra los archivos de cada vídeo', () async {
    final folder = Directory.systemTemp.createTempSync('audios');
    addTearDown(() => folder.deleteSync(recursive: true));
    for (final name in ['a_-1.m4a', 'a_-1.json', 'b.webm', 'c.m4a']) {
      File('${folder.path}/$name').writeAsStringSync('x');
    }
    final files = AudioFilesImpl(() async => folder.path);
    Set<String> left() => {
      for (final file in folder.listSync()) file.uri.pathSegments.last,
    };

    await files.delete('a_-1');
    expect(left(), {'b.webm', 'c.m4a'});

    await files.deleteAllExcept({'c'});
    expect(left(), {'c.m4a'});
  });
}
