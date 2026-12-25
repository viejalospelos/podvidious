import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/presentation/global/controllers/session/session_controller.dart';
import 'package:go_router/go_router.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podvidious/app/presentation/modules/channels/views/channels_view.dart';
import 'package:podvidious/app/presentation/modules/channels/views/channel_videos_view.dart';
import 'package:podvidious/app/presentation/modules/feed/views/feed_view.dart';
import 'package:podvidious/app/presentation/modules/playlists/views/playlists_view.dart';
import 'package:podvidious/app/presentation/modules/playlists/views/playlist_videos_view.dart';
import 'package:podvidious/app/presentation/modules/popular/views/popular_view.dart';
import 'package:podvidious/app/presentation/modules/queue/views/queue_view.dart';
import 'package:podvidious/app/presentation/modules/search/views/search_view.dart';
import 'package:podvidious/app/presentation/modules/settings/views/settings_view.dart';
import 'package:podvidious/app/presentation/modules/setup/views/setup_view.dart';
import 'package:podvidious/app/presentation/modules/shell/views/shell_view.dart';
import 'package:podvidious/app/presentation/routes/app_tab.dart';

const setupPath = '/setup';

final appRouterProvider = Provider<GoRouter>((ref) {
  // El router vuelve a evaluar `redirect` cuando se abre o cierra la sesión.
  final refresh = ValueNotifier(0);
  ref.listen(hasSessionProvider, (_, _) => refresh.value++);

  List<AppTab> visibleTabs() =>
      AppTab.visible(hasSession: ref.read(hasSessionProvider));

  final router = GoRouter(
    initialLocation: visibleTabs().first.path,
    refreshListenable: refresh,
    redirect: (context, state) {
      // Primer arranque: sin instancia no hay nada que enseñar.
      if (ref.read(settingsControllerProvider).instanceUrl == null) {
        return setupPath;
      }
      if (state.uri.path == '/') return visibleTabs().first.path;

      final segment = state.uri.pathSegments.firstOrNull;
      final tab = AppTab.values.where((t) => t.name == segment).firstOrNull;
      if (tab != null && !visibleTabs().contains(tab)) {
        return visibleTabs().first.path;
      }
      return null;
    },
    routes: [
      GoRoute(path: setupPath, builder: (context, state) => const SetupView()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ShellView(shell: shell),
        branches: [
          for (final tab in AppTab.values)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: tab.path,
                  builder: (context, state) => _view(tab),
                  routes: [
                    // Dentro de cada pestaña, para no perder las barras.
                    GoRoute(
                      path: 'search',
                      builder: (context, state) => const SearchView(),
                    ),
                    if (tab == AppTab.playlists)
                      GoRoute(
                        path: 'list/:playlistId',
                        builder: (context, state) => PlaylistVideosView(
                          playlistId: state.pathParameters['playlistId']!,
                          title: state.uri.queryParameters['title'] ?? '',
                        ),
                      ),
                    // Desde cualquier lista se puede visitar el canal.
                    GoRoute(
                      path: 'channel/:channelId',
                      builder: (context, state) => ChannelVideosView(
                        channelId: state.pathParameters['channelId']!,
                        name: state.uri.queryParameters['name'] ?? '',
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

Widget _view(AppTab tab) => switch (tab) {
  AppTab.popular => const PopularView(),
  AppTab.feed => const FeedView(),
  AppTab.playlists => const PlaylistsView(),
  AppTab.channels => const ChannelsView(),
  AppTab.queue => const QueueView(),
  AppTab.settings => const SettingsView(),
};
