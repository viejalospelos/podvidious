import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/widgets/tab_scaffold.dart';
import 'package:podvidious/app/presentation/global/widgets/video_list.dart';
import 'package:podvidious/app/presentation/modules/feed/controller/feed_controller.dart';
import 'package:podvidious/app/presentation/routes/app_tab.dart';

class FeedView extends ConsumerWidget {
  const FeedView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(feedControllerProvider);
    final controller = ref.read(feedControllerProvider.notifier);

    return TabScaffold(
      tab: AppTab.feed,
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: VideoList(
          videos: state.videos,
          loading: state.loading,
          failure: state.failure,
          emptyMessage: context.t.global.emptyFeed,
          onRetry: controller.retry,
          onEndReached: state.hasMore ? controller.loadMore : null,
        ),
      ),
    );
  }
}
