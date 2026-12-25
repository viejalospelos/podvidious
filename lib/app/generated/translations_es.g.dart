///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'translations.g.dart';

// Path: <root>
class TranslationsEs extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsEs({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.es,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <es>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsEs _root = this; // ignore: unused_field

	@override 
	TranslationsEs $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEs(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$errors$es errors = _Translations$errors$es._(_root);
	@override late final _Translations$global$es global = _Translations$global$es._(_root);
	@override late final _Translations$settings$es settings = _Translations$settings$es._(_root);
	@override late final _Translations$setup$es setup = _Translations$setup$es._(_root);
}

// Path: errors
class _Translations$errors$es extends Translations$errors$en {
	_Translations$errors$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get instanceUnreachable => 'No se pudo conectar con la instancia. Si estás fuera de casa, comprueba la VPN.';
	@override String instanceError({required Object detail}) => 'La instancia respondió con el error ${detail}';
	@override String get notInvidious => 'Esa dirección no es un Invidious.';
	@override String get invalidInstanceUrl => 'Escribe una dirección válida';
	@override String get browserUnavailable => 'No se pudo abrir el navegador.';
	@override String get invalidToken => 'La instancia no devolvió un token válido.';
	@override String get tokenNotRevoked => 'Sesión cerrada en el móvil, pero no se pudo revocar el token en la instancia. Puedes borrarlo desde su gestor de tokens.';
	@override String get playlistUrl => 'La URL es de una lista, no de un vídeo.';
	@override String get nothingDownloaded => 'No se descargó nada (¿es un directo en curso?).';
	@override String updateHashMismatch({required Object detail}) => 'La descarga de ${detail} está dañada.';
	@override String get updateNoEjsVersion => 'No se encontró la versión de yt-dlp-ejs que necesita yt-dlp.';
}

// Path: global
class _Translations$global$es extends Translations$global$en {
	_Translations$global$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get languageName => 'Español';
	@override String get popular => 'Populares';
	@override String get feed => 'Novedades';
	@override String get playlists => 'Listas';
	@override String get channels => 'Canales';
	@override String get queue => 'Cola';
	@override String get settings => 'Configuración';
	@override String get settingsTab => 'Ajustes';
	@override String get search => 'Buscar';
	@override String get comingSoon => 'Todavía no está disponible';
	@override String get playbackChannel => 'Reproducción';
	@override String get retry => 'Reintentar';
	@override String get noResults => 'Sin resultados';
	@override String get searchHint => 'Buscar vídeos';
	@override String get emptyPopular => 'La instancia no tiene vídeos populares';
	@override String get live => 'En directo';
	@override String get upcoming => 'Próximamente';
	@override late final _Translations$global$ago$es ago = _Translations$global$ago$es._(_root);
}

// Path: settings
class _Translations$settings$es extends Translations$settings$en {
	_Translations$settings$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get instance => 'Instancia';
	@override String get change => 'Cambiar';
	@override String get test => 'Probar';
	@override String connected({required Object version}) => 'Conectado: Invidious ${version}';
	@override String get session => 'Sesión';
	@override String get login => 'Iniciar sesión';
	@override String get logout => 'Cerrar sesión';
	@override String get loginHelp => 'Se abre tu instancia en el navegador. La app solo recibe un token para leer tus suscripciones y listas.';
	@override String loggedIn({required Object username}) => 'Sesión iniciada como ${username}';
	@override String get audioQuality => 'Calidad de audio';
	@override String get qualityHigh => 'Alta';
	@override String get qualityMedium => 'Media';
	@override String get qualityLow => 'Baja';
	@override String get volume => 'Volumen';
	@override String get volumeOriginal => 'Original';
	@override String get volumeLeveled => 'Nivelado';
	@override String get volumeHelp => 'Nivelado sube las partes bajas y baja las altas. No todos los vídeos lo ofrecen.';
	@override String get language => 'Idioma';
	@override String get languageAuto => 'Automático';
	@override String get update => 'Actualizar';
	@override String get restart => 'Reiniciar';
	@override String get startingPython => 'Arrancando Python…';
	@override String pending({required Object version}) => 'Pendiente: ${version}';
	@override String get upToDate => 'yt-dlp ya está al día';
	@override String updated({required Object version}) => 'yt-dlp ${version} descargado. Reinicia para usarlo.';
}

// Path: setup
class _Translations$setup$es extends Translations$setup$en {
	_Translations$setup$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tu instancia';
	@override String get help => 'Dirección de tu servidor de Invidious.';
	@override String get instanceLabel => 'URL de la instancia';
	@override String get connect => 'Probar y guardar';
}

// Path: global.ago
class _Translations$global$ago$es extends Translations$global$ago$en {
	_Translations$global$ago$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String minutes({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'hace ${n} minuto',
		other: 'hace ${n} minutos',
	);
	@override String hours({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'hace ${n} hora',
		other: 'hace ${n} horas',
	);
	@override String days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'hace ${n} día',
		other: 'hace ${n} días',
	);
	@override String weeks({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'hace ${n} semana',
		other: 'hace ${n} semanas',
	);
	@override String months({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'hace ${n} mes',
		other: 'hace ${n} meses',
	);
	@override String years({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'hace ${n} año',
		other: 'hace ${n} años',
	);
}

/// The flat map containing all translations for locale <es>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEs {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'errors.instanceUnreachable' => 'No se pudo conectar con la instancia. Si estás fuera de casa, comprueba la VPN.',
			'errors.instanceError' => ({required Object detail}) => 'La instancia respondió con el error ${detail}',
			'errors.notInvidious' => 'Esa dirección no es un Invidious.',
			'errors.invalidInstanceUrl' => 'Escribe una dirección válida',
			'errors.browserUnavailable' => 'No se pudo abrir el navegador.',
			'errors.invalidToken' => 'La instancia no devolvió un token válido.',
			'errors.tokenNotRevoked' => 'Sesión cerrada en el móvil, pero no se pudo revocar el token en la instancia. Puedes borrarlo desde su gestor de tokens.',
			'errors.playlistUrl' => 'La URL es de una lista, no de un vídeo.',
			'errors.nothingDownloaded' => 'No se descargó nada (¿es un directo en curso?).',
			'errors.updateHashMismatch' => ({required Object detail}) => 'La descarga de ${detail} está dañada.',
			'errors.updateNoEjsVersion' => 'No se encontró la versión de yt-dlp-ejs que necesita yt-dlp.',
			'global.languageName' => 'Español',
			'global.popular' => 'Populares',
			'global.feed' => 'Novedades',
			'global.playlists' => 'Listas',
			'global.channels' => 'Canales',
			'global.queue' => 'Cola',
			'global.settings' => 'Configuración',
			'global.settingsTab' => 'Ajustes',
			'global.search' => 'Buscar',
			'global.comingSoon' => 'Todavía no está disponible',
			'global.playbackChannel' => 'Reproducción',
			'global.retry' => 'Reintentar',
			'global.noResults' => 'Sin resultados',
			'global.searchHint' => 'Buscar vídeos',
			'global.emptyPopular' => 'La instancia no tiene vídeos populares',
			'global.live' => 'En directo',
			'global.upcoming' => 'Próximamente',
			'global.ago.minutes' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'hace ${n} minuto', other: 'hace ${n} minutos', ), 
			'global.ago.hours' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'hace ${n} hora', other: 'hace ${n} horas', ), 
			'global.ago.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'hace ${n} día', other: 'hace ${n} días', ), 
			'global.ago.weeks' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'hace ${n} semana', other: 'hace ${n} semanas', ), 
			'global.ago.months' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'hace ${n} mes', other: 'hace ${n} meses', ), 
			'global.ago.years' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'hace ${n} año', other: 'hace ${n} años', ), 
			'settings.instance' => 'Instancia',
			'settings.change' => 'Cambiar',
			'settings.test' => 'Probar',
			'settings.connected' => ({required Object version}) => 'Conectado: Invidious ${version}',
			'settings.session' => 'Sesión',
			'settings.login' => 'Iniciar sesión',
			'settings.logout' => 'Cerrar sesión',
			'settings.loginHelp' => 'Se abre tu instancia en el navegador. La app solo recibe un token para leer tus suscripciones y listas.',
			'settings.loggedIn' => ({required Object username}) => 'Sesión iniciada como ${username}',
			'settings.audioQuality' => 'Calidad de audio',
			'settings.qualityHigh' => 'Alta',
			'settings.qualityMedium' => 'Media',
			'settings.qualityLow' => 'Baja',
			'settings.volume' => 'Volumen',
			'settings.volumeOriginal' => 'Original',
			'settings.volumeLeveled' => 'Nivelado',
			'settings.volumeHelp' => 'Nivelado sube las partes bajas y baja las altas. No todos los vídeos lo ofrecen.',
			'settings.language' => 'Idioma',
			'settings.languageAuto' => 'Automático',
			'settings.update' => 'Actualizar',
			'settings.restart' => 'Reiniciar',
			'settings.startingPython' => 'Arrancando Python…',
			'settings.pending' => ({required Object version}) => 'Pendiente: ${version}',
			'settings.upToDate' => 'yt-dlp ya está al día',
			'settings.updated' => ({required Object version}) => 'yt-dlp ${version} descargado. Reinicia para usarlo.',
			'setup.title' => 'Tu instancia',
			'setup.help' => 'Dirección de tu servidor de Invidious.',
			'setup.instanceLabel' => 'URL de la instancia',
			'setup.connect' => 'Probar y guardar',
			_ => null,
		};
	}
}
