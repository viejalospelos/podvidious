import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/widgets/tab_scaffold.dart';
import 'package:podvidious/app/presentation/global/widgets/video_list.dart';
import 'package:podvidious/app/presentation/modules/popular/controller/popular_controller.dart';
import 'package:podvidious/app/presentation/routes/app_tab.dart';

class PopularView extends ConsumerWidget {
  const PopularView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(popularControllerProvider);
    final controller = ref.read(popularControllerProvider.notifier);

    return TabScaffold(
      tab: AppTab.popular,
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: VideoList(
          videos: state.videos,
          loading: state.loading,
          failure: state.failure,
          emptyMessage: context.t.global.emptyPopular,
          onRetry: controller.load,
        ),
      ),
    );
  }
}
