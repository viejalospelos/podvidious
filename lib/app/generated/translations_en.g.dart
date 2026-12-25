///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'translations.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$errors$en errors = Translations$errors$en.internal(_root);
	late final Translations$global$en global = Translations$global$en.internal(_root);
	late final Translations$settings$en settings = Translations$settings$en.internal(_root);
	late final Translations$setup$en setup = Translations$setup$en.internal(_root);
}

// Path: errors
class Translations$errors$en {
	Translations$errors$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Could not connect to the instance. If you are away from home, check the VPN.'
	String get instanceUnreachable => 'Could not connect to the instance. If you are away from home, check the VPN.';

	/// en: 'The instance replied with error {detail}'
	String instanceError({required Object detail}) => 'The instance replied with error ${detail}';

	/// en: 'That address is not an Invidious instance.'
	String get notInvidious => 'That address is not an Invidious instance.';

	/// en: 'Enter a valid address'
	String get invalidInstanceUrl => 'Enter a valid address';

	/// en: 'Could not open the browser.'
	String get browserUnavailable => 'Could not open the browser.';

	/// en: 'The instance did not return a valid token.'
	String get invalidToken => 'The instance did not return a valid token.';

	/// en: 'Logged out on this phone, but the token could not be revoked on the instance. You can delete it in its token manager.'
	String get tokenNotRevoked => 'Logged out on this phone, but the token could not be revoked on the instance. You can delete it in its token manager.';

	/// en: 'That URL is a playlist, not a video.'
	String get playlistUrl => 'That URL is a playlist, not a video.';

	/// en: 'Nothing was downloaded (is it a live stream?).'
	String get nothingDownloaded => 'Nothing was downloaded (is it a live stream?).';

	/// en: 'The download of {detail} is corrupted.'
	String updateHashMismatch({required Object detail}) => 'The download of ${detail} is corrupted.';

	/// en: 'Could not find the yt-dlp-ejs version required by yt-dlp.'
	String get updateNoEjsVersion => 'Could not find the yt-dlp-ejs version required by yt-dlp.';
}

// Path: global
class Translations$global$en {
	Translations$global$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'English'
	String get languageName => 'English';

	/// en: 'Popular'
	String get popular => 'Popular';

	/// en: 'New'
	String get feed => 'New';

	/// en: 'Playlists'
	String get playlists => 'Playlists';

	/// en: 'Channels'
	String get channels => 'Channels';

	/// en: 'Queue'
	String get queue => 'Queue';

	/// en: 'Settings'
	String get settings => 'Settings';

	/// en: 'Settings'
	String get settingsTab => 'Settings';

	/// en: 'Search'
	String get search => 'Search';

	/// en: 'Not available yet'
	String get comingSoon => 'Not available yet';

	/// en: 'Playback'
	String get playbackChannel => 'Playback';

	/// en: 'Retry'
	String get retry => 'Retry';

	/// en: 'No results'
	String get noResults => 'No results';

	/// en: 'Search videos'
	String get searchHint => 'Search videos';

	/// en: 'The instance has no popular videos'
	String get emptyPopular => 'The instance has no popular videos';

	/// en: 'Live'
	String get live => 'Live';

	/// en: 'Upcoming'
	String get upcoming => 'Upcoming';

	late final Translations$global$ago$en ago = Translations$global$ago$en.internal(_root);
}

// Path: settings
class Translations$settings$en {
	Translations$settings$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Instance'
	String get instance => 'Instance';

	/// en: 'Change'
	String get change => 'Change';

	/// en: 'Test'
	String get test => 'Test';

	/// en: 'Connected: Invidious {version}'
	String connected({required Object version}) => 'Connected: Invidious ${version}';

	/// en: 'Account'
	String get session => 'Account';

	/// en: 'Log in'
	String get login => 'Log in';

	/// en: 'Log out'
	String get logout => 'Log out';

	/// en: 'Your instance opens in the browser. The app only receives a token to read your subscriptions and playlists.'
	String get loginHelp => 'Your instance opens in the browser. The app only receives a token to read your subscriptions and playlists.';

	/// en: 'Logged in as {username}'
	String loggedIn({required Object username}) => 'Logged in as ${username}';

	/// en: 'Audio quality'
	String get audioQuality => 'Audio quality';

	/// en: 'High'
	String get qualityHigh => 'High';

	/// en: 'Medium'
	String get qualityMedium => 'Medium';

	/// en: 'Low'
	String get qualityLow => 'Low';

	/// en: 'Volume'
	String get volume => 'Volume';

	/// en: 'Original'
	String get volumeOriginal => 'Original';

	/// en: 'Leveled'
	String get volumeLeveled => 'Leveled';

	/// en: 'Leveled raises quiet parts and lowers loud ones. Not every video offers it.'
	String get volumeHelp => 'Leveled raises quiet parts and lowers loud ones. Not every video offers it.';

	/// en: 'Language'
	String get language => 'Language';

	/// en: 'Automatic'
	String get languageAuto => 'Automatic';

	/// en: 'Update'
	String get update => 'Update';

	/// en: 'Restart'
	String get restart => 'Restart';

	/// en: 'Starting Python…'
	String get startingPython => 'Starting Python…';

	/// en: 'Pending: {version}'
	String pending({required Object version}) => 'Pending: ${version}';

	/// en: 'yt-dlp is up to date'
	String get upToDate => 'yt-dlp is up to date';

	/// en: 'yt-dlp {version} downloaded. Restart to use it.'
	String updated({required Object version}) => 'yt-dlp ${version} downloaded. Restart to use it.';
}

// Path: setup
class Translations$setup$en {
	Translations$setup$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Your instance'
	String get title => 'Your instance';

	/// en: 'Address of your Invidious server.'
	String get help => 'Address of your Invidious server.';

	/// en: 'Instance URL'
	String get instanceLabel => 'Instance URL';

	/// en: 'Test and save'
	String get connect => 'Test and save';
}

// Path: global.ago
class Translations$global$ago$en {
	Translations$global$ago$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {{n} minute ago} (other) {{n} minutes ago}'
	String minutes({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} minute ago',
		other: '${n} minutes ago',
	);

	/// en: '(one) {{n} hour ago} (other) {{n} hours ago}'
	String hours({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} hour ago',
		other: '${n} hours ago',
	);

	/// en: '(one) {{n} day ago} (other) {{n} days ago}'
	String days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} day ago',
		other: '${n} days ago',
	);

	/// en: '(one) {{n} week ago} (other) {{n} weeks ago}'
	String weeks({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} week ago',
		other: '${n} weeks ago',
	);

	/// en: '(one) {{n} month ago} (other) {{n} months ago}'
	String months({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} month ago',
		other: '${n} months ago',
	);

	/// en: '(one) {{n} year ago} (other) {{n} years ago}'
	String years({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} year ago',
		other: '${n} years ago',
	);
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'errors.instanceUnreachable' => 'Could not connect to the instance. If you are away from home, check the VPN.',
			'errors.instanceError' => ({required Object detail}) => 'The instance replied with error ${detail}',
			'errors.notInvidious' => 'That address is not an Invidious instance.',
			'errors.invalidInstanceUrl' => 'Enter a valid address',
			'errors.browserUnavailable' => 'Could not open the browser.',
			'errors.invalidToken' => 'The instance did not return a valid token.',
			'errors.tokenNotRevoked' => 'Logged out on this phone, but the token could not be revoked on the instance. You can delete it in its token manager.',
			'errors.playlistUrl' => 'That URL is a playlist, not a video.',
			'errors.nothingDownloaded' => 'Nothing was downloaded (is it a live stream?).',
			'errors.updateHashMismatch' => ({required Object detail}) => 'The download of ${detail} is corrupted.',
			'errors.updateNoEjsVersion' => 'Could not find the yt-dlp-ejs version required by yt-dlp.',
			'global.languageName' => 'English',
			'global.popular' => 'Popular',
			'global.feed' => 'New',
			'global.playlists' => 'Playlists',
			'global.channels' => 'Channels',
			'global.queue' => 'Queue',
			'global.settings' => 'Settings',
			'global.settingsTab' => 'Settings',
			'global.search' => 'Search',
			'global.comingSoon' => 'Not available yet',
			'global.playbackChannel' => 'Playback',
			'global.retry' => 'Retry',
			'global.noResults' => 'No results',
			'global.searchHint' => 'Search videos',
			'global.emptyPopular' => 'The instance has no popular videos',
			'global.live' => 'Live',
			'global.upcoming' => 'Upcoming',
			'global.ago.minutes' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} minute ago', other: '${n} minutes ago', ), 
			'global.ago.hours' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} hour ago', other: '${n} hours ago', ), 
			'global.ago.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} day ago', other: '${n} days ago', ), 
			'global.ago.weeks' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} week ago', other: '${n} weeks ago', ), 
			'global.ago.months' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} month ago', other: '${n} months ago', ), 
			'global.ago.years' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} year ago', other: '${n} years ago', ), 
			'settings.instance' => 'Instance',
			'settings.change' => 'Change',
			'settings.test' => 'Test',
			'settings.connected' => ({required Object version}) => 'Connected: Invidious ${version}',
			'settings.session' => 'Account',
			'settings.login' => 'Log in',
			'settings.logout' => 'Log out',
			'settings.loginHelp' => 'Your instance opens in the browser. The app only receives a token to read your subscriptions and playlists.',
			'settings.loggedIn' => ({required Object username}) => 'Logged in as ${username}',
			'settings.audioQuality' => 'Audio quality',
			'settings.qualityHigh' => 'High',
			'settings.qualityMedium' => 'Medium',
			'settings.qualityLow' => 'Low',
			'settings.volume' => 'Volume',
			'settings.volumeOriginal' => 'Original',
			'settings.volumeLeveled' => 'Leveled',
			'settings.volumeHelp' => 'Leveled raises quiet parts and lowers loud ones. Not every video offers it.',
			'settings.language' => 'Language',
			'settings.languageAuto' => 'Automatic',
			'settings.update' => 'Update',
			'settings.restart' => 'Restart',
			'settings.startingPython' => 'Starting Python…',
			'settings.pending' => ({required Object version}) => 'Pending: ${version}',
			'settings.upToDate' => 'yt-dlp is up to date',
			'settings.updated' => ({required Object version}) => 'yt-dlp ${version} downloaded. Restart to use it.',
			'setup.title' => 'Your instance',
			'setup.help' => 'Address of your Invidious server.',
			'setup.instanceLabel' => 'Instance URL',
			'setup.connect' => 'Test and save',
			_ => null,
		};
	}
}
