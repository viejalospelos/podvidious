import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/widgets/centered_scrollable.dart';
import 'package:podvidious/app/presentation/global/widgets/failure_view.dart';
import 'package:podvidious/app/presentation/global/widgets/tab_scaffold.dart';
import 'package:podvidious/app/presentation/modules/channels/controller/channels_controller.dart';
import 'package:podvidious/app/presentation/modules/channels/views/widgets/channel_avatar.dart';
import 'package:podvidious/app/presentation/routes/app_tab.dart';

class ChannelsView extends ConsumerWidget {
  const ChannelsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final state = ref.watch(channelsControllerProvider);
    final controller = ref.read(channelsControllerProvider.notifier);
    final channels = state.channels;
    final failure = state.failure;

    final Widget body;
    if (channels.isEmpty) {
      body = CenteredScrollable(
        child: state.loading
            ? const CircularProgressIndicator()
            : failure != null
            ? FailureView(failure, onRetry: controller.load)
            : Text(t.global.noSubscriptions),
      );
    } else {
      body = ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: channels.length + (failure == null ? 0 : 1),
        itemBuilder: (context, index) {
          // El fallo al actualizar se enseña sobre lo que ya había.
          if (failure != null && index == 0) {
            return FailureView(failure, onRetry: controller.load);
          }
          final channel = channels[index - (failure == null ? 0 : 1)];

          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            leading: ChannelAvatar(channel),
            title: Text(
              channel.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => context.go(
              AppTab.channels.channelPath(channel.id, channel.name),
            ),
          );
        },
      );
    }

    return TabScaffold(
      tab: AppTab.channels,
      body: RefreshIndicator(onRefresh: controller.refresh, child: body),
    );
  }
}
