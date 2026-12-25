import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/application/models/channel.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/widgets/video_list.dart';
import 'package:podvidious/app/presentation/modules/channels/controller/channel_videos_controller.dart';
import 'package:podvidious/app/presentation/modules/channels/views/widgets/subscription_header.dart';
import 'package:podvidious/app/presentation/routes/app_tab.dart';

class ChannelVideosView extends ConsumerWidget {
  const ChannelVideosView({
    super.key,
    required this.channelId,
    required this.name,
  });

  final String channelId;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final provider = channelVideosControllerProvider(channelId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          IconButton(
            tooltip: t.global.search,
            icon: const Icon(Icons.search),
            // Encima del canal, para volver a él con «atrás».
            onPressed: () => context.push(
              AppTab.of(GoRouterState.of(context).uri).searchPath,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SubscriptionHeader(Channel(id: channelId, name: name)),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.load,
              child: VideoList(
                videos: state.timeline.videos,
                loading: state.loading,
                failure: state.failure,
                emptyMessage: t.global.noVideos,
                onRetry: controller.retry,
                onEndReached: state.timeline.next == null
                    ? null
                    : controller.loadMore,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
