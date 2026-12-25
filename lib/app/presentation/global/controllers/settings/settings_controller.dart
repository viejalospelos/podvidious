import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/application/models/app_settings.dart';
import 'package:podvidious/app/application/models/audio_quality.dart';
import 'package:podvidious/app/application/models/audio_variant.dart';
import 'package:podvidious/app/application/models/appearance.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/apply_language.dart';

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

/// Ajustes guardados. Cada cambio se persiste.
class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  Future<void> setInstanceUrl(String url) =>
      _save(state.copyWith(instanceUrl: url));

  Future<void> setQuality(AudioQuality quality) =>
      _save(state.copyWith(quality: quality));

  Future<void> setVariant(AudioVariant variant) =>
      _save(state.copyWith(variant: variant));

  Future<void> setLanguage(String? code) async {
    applyLanguage(code);
    await _save(state.copyWith(languageCode: code));
    await ref.read(downloadEngineProvider).setNotificationLanguage(code);
  }

  Future<void> setThemeMode(AppThemeMode mode) =>
      _save(state.copyWith(themeMode: mode));

  Future<void> setSeedColor(int color) =>
      _save(state.copyWith(seedColor: color));

  Future<void> _save(AppSettings settings) {
    state = settings;
    return ref.read(settingsRepositoryProvider).save(settings);
  }
}
