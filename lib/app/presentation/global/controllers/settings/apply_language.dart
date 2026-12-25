import 'package:podvidious/app/generated/translations.g.dart';

/// Cambia el idioma de la interfaz. Sin código, o con uno sin traducciones, se
/// sigue al móvil (y sus cambios); si el del móvil no está, sale en inglés.
void applyLanguage(String? code) {
  final locale = AppLocale.values
      .where((locale) => locale.languageCode == code)
      .firstOrNull;

  locale == null
      ? LocaleSettings.useDeviceLocaleSync()
      : LocaleSettings.setLocaleSync(locale);
}
