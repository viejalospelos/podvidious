import 'package:podvidious/app/application/contracts/settings_repository.dart';
import 'package:podvidious/app/application/models/appearance.dart';
import 'package:podvidious/app/application/models/app_settings.dart';
import 'package:podvidious/app/application/models/audio_quality.dart';
import 'package:podvidious/app/application/models/audio_variant.dart';
import 'package:podvidious/app/infrastructure/services/database/app_database.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._database);

  final AppDatabase _database;

  static const _instanceUrl = 'instanceUrl';
  static const _quality = 'quality';
  static const _variant = 'variant';
  static const _language = 'language';
  static const _themeMode = 'themeMode';
  static const _seedColor = 'seedColor';

  @override
  Future<AppSettings> load() async {
    final entries = await _database.select(_database.settingsEntries).get();
    final values = {for (final entry in entries) entry.name: entry.value};

    const defaults = AppSettings();

    return AppSettings(
      themeMode:
          AppThemeMode.values.asNameMap()[values[_themeMode]] ??
          defaults.themeMode,
      seedColor: int.tryParse(values[_seedColor] ?? '') ?? defaults.seedColor,
      languageCode: values[_language],
      instanceUrl: values[_instanceUrl],
      quality:
          AudioQuality.values.asNameMap()[values[_quality]] ?? defaults.quality,
      variant:
          AudioVariant.values.asNameMap()[values[_variant]] ??
          AudioVariant.original,
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    final url = settings.instanceUrl;
    final language = settings.languageCode;
    await _database.batch((batch) {
      // Sin idioma elegido no hay fila: se sigue al móvil.
      if (language == null) {
        batch.deleteWhere(
          _database.settingsEntries,
          (entry) => entry.name.equals(_language),
        );
      }
      batch.insertAllOnConflictUpdate(_database.settingsEntries, [
        SettingsEntriesCompanion.insert(
          name: _themeMode,
          value: settings.themeMode.name,
        ),
        SettingsEntriesCompanion.insert(
          name: _seedColor,
          value: '${settings.seedColor}',
        ),
        if (language != null)
          SettingsEntriesCompanion.insert(name: _language, value: language),
        if (url != null)
          SettingsEntriesCompanion.insert(name: _instanceUrl, value: url),
        SettingsEntriesCompanion.insert(
          name: _quality,
          value: settings.quality.name,
        ),
        SettingsEntriesCompanion.insert(
          name: _variant,
          value: settings.variant.name,
        ),
      ]);
    });
  }
}
