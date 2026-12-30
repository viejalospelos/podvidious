import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Lo que va dentro de la APK y Flutter no recoge solo en la página de
/// licencias: cada archivo de `assets/licenses` y a qué componentes cubre.
/// Al añadir una dependencia nativa o de Python hay que apuntarla aquí.
const _nativeLicenses = {
  'unlicense': ['yt-dlp', 'yt-dlp-ejs'],
  'meriyah': ['meriyah (yt-dlp-ejs)'],
  'astring': ['astring (yt-dlp-ejs)'],
  'quickjs-ng': ['QuickJS-NG'],
  'chaquopy': ['Chaquopy'],
  'python': ['Python'],
  'apache-2.0': ['OpenSSL', 'AndroidX', 'AndroidX Media3', 'Kotlin'],
  'sqlite': ['SQLite'],
  'libffi': ['libffi'],
  'bzip2': ['bzip2'],
  'xz': ['XZ Utils'],
  'expat': ['Expat'],
  'libmpdec': ['libmpdec'],
  'mozilla-ca': ['Mozilla CA certificates'],
};

void registerNativeLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: file, value: packages)
        in _nativeLicenses.entries) {
      yield LicenseEntryWithLineBreaks(
        packages,
        await rootBundle.loadString('assets/licenses/$file.txt'),
      );
    }
  });
}
