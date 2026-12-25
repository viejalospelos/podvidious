import 'dart:ffi';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/application/models/app_settings.dart';
import 'package:podvidious/app/application/models/audio_quality.dart';
import 'package:podvidious/app/application/models/audio_variant.dart';
import 'package:podvidious/app/infrastructure/gateways_imp/settings_repository_impl.dart';
import 'package:podvidious/app/infrastructure/services/database/app_database.dart';
import 'package:sqlite3/open.dart';

void main() {
  // En el PC de desarrollo no está el enlace `libsqlite3.so`.
  open.overrideFor(
    OperatingSystem.linux,
    () => DynamicLibrary.open('libsqlite3.so.0'),
  );

  test('guarda y recupera los ajustes', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = SettingsRepositoryImpl(database);

    expect(await repository.load(), const AppSettings());

    const settings = AppSettings(
      instanceUrl: 'http://casa:3000',
      quality: AudioQuality.low,
      variant: AudioVariant.leveled,
      languageCode: 'en',
    );
    await repository.save(settings);
    await repository.save(settings);

    expect(await repository.load(), settings);

    // Volver a «Del móvil» borra el idioma guardado.
    await repository.save(settings.copyWith(languageCode: null));
    expect((await repository.load()).languageCode, isNull);
  });
}
