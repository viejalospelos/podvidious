import 'dart:math';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podtube/app/providers.dart';

/// Reproductor fijo abajo.
class MiniPlayer extends HookConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final handler = ref.watch(audioHandlerProvider);
    final item = useStream(handler.mediaItem).data;

    return item == null ? const SizedBox.shrink() : _PlayerBar(item);
  }
}

class _PlayerBar extends HookConsumerWidget {
  const _PlayerBar(this.item);

  final MediaItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final handler = ref.watch(audioHandlerProvider);
    final playing = useStream(handler.playbackState).data?.playing ?? false;
    final position =
        useStream(useMemoized(() => AudioService.position)).data ??
        Duration.zero;
    // Mientras se arrastra, el deslizador no sigue a la reproducción.
    final drag = useState<double?>(null);

    final total = (item.duration?.inMilliseconds ?? 0).toDouble();
    final current = min(
      drag.value ?? position.inMilliseconds.toDouble(),
      total,
    );

    // El margen inferior del sistema lo pone la barra de navegación.
    return Material(
      elevation: 8,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              '${_format(Duration(milliseconds: current.round()))} / '
              '${_format(item.duration ?? Duration.zero)}',
            ),
            trailing: IconButton.filled(
              icon: Icon(playing ? Icons.pause : Icons.play_arrow),
              onPressed: playing ? handler.pause : handler.play,
            ),
          ),
          Slider(
            value: current,
            max: total,
            onChanged: (value) => drag.value = value,
            onChangeEnd: (value) async {
              await handler.seek(Duration(milliseconds: value.round()));
              drag.value = null;
            },
          ),
        ],
      ),
    );
  }

  String _format(Duration duration) {
    String two(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final rest =
        '${two(duration.inMinutes % 60)}:${two(duration.inSeconds % 60)}';
    return hours > 0 ? '$hours:$rest' : rest;
  }
}
