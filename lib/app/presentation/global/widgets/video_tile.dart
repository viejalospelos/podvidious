import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/application/models/video.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/controllers/queue/queue_controller.dart';
import 'package:podvidious/app/presentation/global/utils/formats.dart';
import 'package:podvidious/app/presentation/global/widgets/thumbnail.dart';

/// Fila de un vídeo: miniatura con la duración, título, canal y antigüedad.
class VideoTile extends ConsumerWidget {
  const VideoTile(this.video, {super.key, required this.onTap});

  final Video video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = Theme.of(context);
    final playing = ref.watch(
      currentVideoIdProvider.select((id) => id.value == video.id),
    );
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final published = video.published;
    final views = video.views ?? 0;

    final row = InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            _Thumbnail(video),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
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
                  // En lo no disponible, ni la fecha ni las visualizaciones
                  // que da la instancia dicen nada.
                  if (!video.unavailable)
                    Row(
                      spacing: 6,
                      children: [
                        // Un 0 es «sin dato».
                        if (views > 0)
                          _Tag(
                            formatCount(views, t.$meta.locale.languageCode),
                            icon: Icons.visibility_outlined,
                            color: theme.colorScheme.surfaceContainerHighest,
                            foreground: theme.colorScheme.onSurfaceVariant,
                          ),
                        if (published != null)
                          Flexible(
                            child: Text(
                              formatTimeAgo(t, published),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: muted,
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    // `Material` para que la onda al pulsar se vea sobre el color.
    return Material(
      color: playing
          ? theme.colorScheme.secondaryContainer
          : Colors.transparent,
      child: row,
    );
  }
}

/// Etiqueta pequeña, con icono opcional.
class _Tag extends StatelessWidget {
  const _Tag(
    this.text, {
    required this.color,
    required this.foreground,
    this.icon,
  });

  final String text;
  final Color color;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 3,
          children: [
            if (icon != null) Icon(icon, size: 12, color: foreground),
            Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumbnail extends ConsumerWidget {
  const _Thumbnail(this.video);

  final Video video;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final colors = Theme.of(context).colorScheme;
    final noAudio = ref.watch(
      queueControllerProvider.select((q) => q.noAudio.contains(video.id)),
    );
    final playing = ref.watch(
      currentVideoIdProvider.select((id) => id.value == video.id),
    );

    final badge = video.live
        ? t.global.live
        : video.upcoming
        ? t.global.upcoming
        : video.unavailable
        ? t.global.unavailable
        // En una lista parcial puede faltar sin que pase nada.
        : video.duration > Duration.zero
        ? formatDuration(video.duration)
        : null;

    return Thumbnail(
      url: video.thumbnail,
      overlays: [
        // Debajo de las etiquetas, que se sigan leyendo.
        if (playing) const PlayingOverlay(),
        // Directo ya terminado, en la esquina opuesta a la duración.
        if (video.recorded)
          Positioned(
            left: 4,
            top: 4,
            child: _Tag(
              t.global.recorded,
              color: colors.secondaryContainer,
              foreground: colors.onSecondaryContainer,
            ),
          ),
        if (noAudio)
          ThumbnailBadge(t.global.noAudioBadge, color: Colors.red.shade800)
        else if (badge != null)
          ThumbnailBadge(
            badge,
            color: video.live ? Colors.red.shade800 : Colors.black87,
          ),
      ],
    );
  }
}
