import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:podvidious/app/application/models/audio_quality.dart';
import 'package:podvidious/app/application/models/audio_variant.dart';
import 'package:podvidious/app/application/models/appearance.dart';

part 'app_settings.freezed.dart';

@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    /// `null` hasta el primer arranque.
    String? instanceUrl,
    @Default(AudioQuality.low) AudioQuality quality,
    @Default(AppThemeMode.system) AppThemeMode themeMode,

    /// ARGB del que sale el color principal.
    @Default(0xFFFF5722) int seedColor,

    @Default(AudioVariant.original) AudioVariant variant,

    /// Código del idioma elegido; `null` sigue al móvil.
    String? languageCode,
  }) = _AppSettings;
}
