import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podtube/app/generated/translations.g.dart';
import 'package:podtube/app/presentation/global/widgets/video_list.dart';
import 'package:podtube/app/presentation/modules/playlists/controller/playlist_videos_controller.dart';
import 'package:podtube/app/presentation/routes/app_tab.dart';

class PlaylistVideosView extends ConsumerWidget {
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

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: t.global.search,
            icon: const Icon(Icons.search),
            // Encima de la lista, para volver a ella con «atrás».
            onPressed: () => context.push(AppTab.playlists.searchPath),
          ),
        ],
      ),
      body: RefreshIndicator(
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
    );
  }
}
