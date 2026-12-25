import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/widgets/centered_scrollable.dart';
import 'package:podvidious/app/presentation/global/widgets/failure_view.dart';
import 'package:podvidious/app/presentation/global/widgets/tab_scaffold.dart';
import 'package:podvidious/app/presentation/modules/playlists/controller/playlists_controller.dart';
import 'package:podvidious/app/presentation/modules/playlists/views/widgets/playlist_tile.dart';
import 'package:podvidious/app/presentation/routes/app_tab.dart';

class PlaylistsView extends ConsumerWidget {
  const PlaylistsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final state = ref.watch(playlistsControllerProvider);
    final controller = ref.read(playlistsControllerProvider.notifier);
    final playlists = state.playlists;
    final failure = state.failure;

    final Widget body;
    if (playlists.isEmpty) {
      body = CenteredScrollable(
        child: state.loading
            ? const CircularProgressIndicator()
            : failure != null
            ? FailureView(failure, onRetry: controller.load)
            : Text(t.global.noPlaylists),
      );
    } else {
      body = ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: playlists.length + (failure == null ? 0 : 1),
        itemBuilder: (context, index) {
          // El fallo al actualizar se enseña sobre lo que ya había.
          if (failure != null && index == 0) {
            return FailureView(failure, onRetry: controller.load);
          }
          final playlist = playlists[index - (failure == null ? 0 : 1)];

          return PlaylistTile(
            playlist,
            onTap: () =>
                context.go(AppTab.playlistPath(playlist.id, playlist.title)),
          );
        },
      );
    }

    return TabScaffold(
      tab: AppTab.playlists,
      body: RefreshIndicator(onRefresh: controller.load, child: body),
    );
  }
}
