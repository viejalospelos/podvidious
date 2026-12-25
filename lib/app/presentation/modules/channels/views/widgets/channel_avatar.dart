import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/application/models/channel.dart';
import 'package:podvidious/app/presentation/modules/channels/controller/channels_controller.dart';

/// Avatar del canal; mientras llega, o si no hay, su inicial.
class ChannelAvatar extends ConsumerWidget {
  const ChannelAvatar(this.channel, {super.key});

  final Channel channel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = ref.watch(channelAvatarProvider(channel.id)).value;
    final initial = channel.name.isEmpty
        ? '?'
        : channel.name.characters.first.toUpperCase();

    return CircleAvatar(
      radius: 24,
      foregroundImage: url == null ? null : NetworkImage(url),
      // Si la imagen falla se queda la inicial.
      onForegroundImageError: url == null ? null : (_, _) {},
      child: Text(initial),
    );
  }
}
