import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/controllers/queue/queue_controller.dart';
import 'package:podvidious/app/presentation/global/controllers/session/session_controller.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podvidious/app/presentation/global/utils/failure_message.dart';
import 'package:podvidious/app/presentation/global/widgets/video_list.dart';
import 'package:podvidious/app/presentation/modules/playlists/controller/playlist_videos_controller.dart';
import 'package:podvidious/app/presentation/modules/playlists/controller/playlists_controller.dart';
import 'package:podvidious/app/presentation/routes/app_tab.dart';

class PlaylistVideosView extends HookConsumerWidget {
  const PlaylistVideosView({
    super.key,
    required this.playlistId,
    required this.title,
  });

  final String playlistId;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final provider = playlistVideosControllerProvider(playlistId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    // Trayendo el resto de la lista antes de pasarla a la cola.
    final busy = useState(false);

    void say(String message) => ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));

    Future<void> send({required bool play}) async {
      busy.value = true;
      final videos = await controller.loadAll();
      if (!context.mounted) return;
      busy.value = false;
      if (videos == null) return;
      if (videos.isEmpty) return say(t.playlists.nothingToPlay);

      final queue = ref.read(queueControllerProvider.notifier);
      if (play) {
        await queue.playAll(videos);
        return;
      }
      final added = await queue.addAll(videos);
      if (!context.mounted) return;
      say(added == 0 ? t.playlists.nothingNew : t.playlists.queued(n: added));
    }

    Future<void> delete() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(t.playlists.deleteTitle(name: title)),
          content: Text(t.playlists.deleteBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(false),
              child: Text(t.global.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialog).pop(true),
              child: Text(t.playlists.confirmDelete),
            ),
          ],
        ),
      );
      final url = ref.read(settingsControllerProvider).instanceUrl;
      final session = ref.read(sessionControllerProvider).session;
      if (!(confirmed ?? false) || url == null || session == null) return;

      final result = await ref
          .read(playlistRepositoryProvider)
          .delete(url, session, playlistId);
      if (!context.mounted) return;

      switch (result) {
        case Left(value: final failure):
          say(failureMessage(t, failure));
        case Right():
          ref.invalidate(playlistsControllerProvider);
          say(t.playlists.deleted);
          context.go(AppTab.playlists.path);
      }
    }

    final canSend = state.videos.isNotEmpty && !busy.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: t.playlists.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: delete,
          ),
          IconButton(
            tooltip: t.global.search,
            icon: const Icon(Icons.search),
            // Encima de la lista, para volver a ella con «atrás».
            onPressed: () => context.push(AppTab.playlists.searchPath),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: canSend ? () => send(play: true) : null,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(t.global.play),
                  ),
                ),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: canSend ? () => send(play: false) : null,
                    icon: const Icon(Icons.playlist_add),
                    label: Text(t.playlists.enqueue),
                  ),
                ),
              ],
            ),
          ),
          if (busy.value) const LinearProgressIndicator(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.load,
              child: VideoList(
                videos: state.videos,
                loading: state.loading,
                failure: state.failure,
                emptyMessage: t.global.emptyPlaylist,
                onRetry: controller.retry,
                onEndReached: state.hasMore ? controller.loadMore : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
