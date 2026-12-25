import 'package:flutter/material.dart';
import 'package:podvidious/app/application/models/queue_item.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/utils/failure_message.dart';
import 'package:podvidious/app/presentation/global/utils/formats.dart';
import 'package:podvidious/app/presentation/global/widgets/thumbnail.dart';

class QueueTile extends StatelessWidget {
  const QueueTile(
    this.item, {
    super.key,
    required this.index,
    required this.playing,
    required this.downloading,
    required this.progress,
    required this.noAudio,
    required this.onTap,
  });

  final QueueItem item;
  final int index;

  /// Cargado en el reproductor.
  final bool playing;
  final bool downloading;

  /// De 0 a 1, o `null` mientras se prepara.
  final double? progress;
  final bool noAudio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final video = item.video;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );

    return Material(
      color: playing ? colors.secondaryContainer : colors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 0, 8),
          child: Row(
            spacing: 10,
            children: [
              Thumbnail(
                url: video.thumbnail,
                width: 112,
                overlays: [
                  if (playing) const PlayingOverlay(),
                  if (noAudio)
                    ThumbnailBadge(
                      t.global.noAudioBadge,
                      color: Colors.red.shade800,
                    )
                  else if (video.duration > Duration.zero)
                    ThumbnailBadge(formatDuration(video.duration)),
                ],
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(
                      video.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      video.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                    _status(context, muted),
                  ],
                ),
              ),
              ReorderableDragStartListener(
                index: index,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(Icons.drag_handle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _status(BuildContext context, TextStyle? muted) {
    final t = context.t;
    final colors = Theme.of(context).colorScheme;

    if (downloading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text(
            progress == null
                ? t.global.preparing
                : '${(progress! * 100).round()} %',
            style: muted,
          ),
          LinearProgressIndicator(value: progress),
        ],
      );
    }

    final failure = item.failure;
    if (failure != null) {
      return Text(
        failureMessage(t, failure),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: muted?.copyWith(color: colors.error),
      );
    }

    final audio = item.audio;
    if (audio == null) return Text(t.queue.notDownloaded, style: muted);

    final megabytes = (audio.size / (1024 * 1024)).round();
    return Row(
      spacing: 4,
      children: [
        Icon(Icons.download_done, size: 14, color: colors.primary),
        Flexible(
          child: Text(
            '${t.queue.downloaded} · $megabytes MB',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
        ),
      ],
    );
  }
}
