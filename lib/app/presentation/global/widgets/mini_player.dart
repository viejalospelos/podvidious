import 'dart:math';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/application/models/video.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/controllers/queue/queue_controller.dart';
import 'package:podvidious/app/presentation/global/utils/formats.dart';

/// Reproductor fijo abajo.
class MiniPlayer extends HookConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final handler = ref.watch(audioHandlerProvider);
    final item = useStream(handler.mediaItem).data;

    final waiting = ref.watch(
      queueControllerProvider.select(
        (queue) => queue.items
            .where((i) => i.id == queue.pendingId)
            .firstOrNull
            ?.video,
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (waiting != null) _DownloadBar(waiting),
        if (item != null) _PlayerBar(item),
      ],
    );
  }
}

/// Descarga de lo que sonará al terminar.
class _DownloadBar extends ConsumerWidget {
  const _DownloadBar(this.video);

  final Video video;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final progress = ref.watch(
      queueControllerProvider.select((q) => q.downloading[video.id]),
    );

    // Baja y sin sombra: puede ir encima del reproductor.
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LinearProgressIndicator(value: progress),
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 4),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    video.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Text(
                  progress == null
                      ? t.global.preparing
                      : '${(progress * 100).round()} %',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                IconButton(
                  tooltip: t.global.cancel,
                  icon: const Icon(Icons.close),
                  onPressed: ref
                      .read(queueControllerProvider.notifier)
                      .cancelPending,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerBar extends HookConsumerWidget {
  const _PlayerBar(this.item);

  final MediaItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final handler = ref.watch(audioHandlerProvider);
    final playing = useStream(handler.playbackState).data?.playing ?? false;
    final position = ref.watch(playbackPositionProvider).value ?? Duration.zero;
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
              '${formatDuration(Duration(milliseconds: current.round()))} / '
              '${formatDuration(item.duration ?? Duration.zero)}',
            ),
            trailing: IconButton.filled(
              // La fila daría al icono su color apagado.
              color: Theme.of(context).colorScheme.onPrimary,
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
}
