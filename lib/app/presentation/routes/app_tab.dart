import 'package:flutter/material.dart';
import 'package:podtube/app/presentation/global/text/texts.dart';

/// Pestañas de la barra inferior. El orden es el de las ramas del router.
enum AppTab {
  popular(popularTitle, popularTitle, Icons.local_fire_department_outlined),
  feed(feedTitle, feedTitle, Icons.new_releases_outlined),
  playlists(playlistsTitle, playlistsTitle, Icons.playlist_play),
  channels(channelsTitle, channelsTitle, Icons.subscriptions_outlined),
  queue(queueTitle, queueTitle, Icons.queue_music),
  settings(settingsTitle, settingsTabLabel, Icons.settings_outlined);

  const AppTab(this.title, this.label, this.icon);

  final String title;
  final String label;
  final IconData icon;

  String get path => '/$name';
  String get searchPath => '$path/search';

  /// Sin sesión no hay novedades, listas ni canales; con ella, Novedades
  /// sustituye a Populares.
  static List<AppTab> visible({required bool hasSession}) => hasSession
      ? const [feed, playlists, channels, queue, settings]
      : const [popular, queue, settings];
}
