import 'package:flutter/material.dart';
import 'package:podvidious/app/generated/translations.g.dart';

/// Pestañas de la barra inferior. El orden es el de las ramas del router.
enum AppTab {
  popular(Icons.local_fire_department_outlined),
  feed(Icons.new_releases_outlined),
  playlists(Icons.playlist_play),
  channels(Icons.subscriptions_outlined),
  queue(Icons.queue_music),
  settings(Icons.settings_outlined);

  const AppTab(this.icon);

  final IconData icon;

  String title(Translations t) => switch (this) {
    popular => t.global.popular,
    feed => t.global.feed,
    playlists => t.global.playlists,
    channels => t.global.channels,
    queue => t.global.queue,
    settings => t.global.settings,
  };

  /// En la barra inferior «Configuración» no cabe.
  String label(Translations t) =>
      this == settings ? t.global.settingsTab : title(t);

  String get path => '/$name';
  String get searchPath => '$path/search';

  /// Los vídeos de una lista, dentro de la pestaña Listas.
  static String playlistPath(String id, String title) => Uri(
    path: '${playlists.path}/list/$id',
    queryParameters: {'title': title},
  ).toString();

  /// Los vídeos de un canal, dentro de esta pestaña.
  String channelPath(String id, String name) => Uri(
    path: '$path/channel/$id',
    queryParameters: {'name': name},
  ).toString();

  /// La pestaña de una ruta como `/popular/search`.
  static AppTab of(Uri location) =>
      values.asNameMap()[location.pathSegments.firstOrNull] ?? settings;

  /// Sin sesión no hay novedades, listas ni canales; con ella, Novedades
  /// sustituye a Populares.
  static List<AppTab> visible({required bool hasSession}) => hasSession
      ? const [feed, playlists, channels, queue, settings]
      : const [popular, queue, settings];
}
