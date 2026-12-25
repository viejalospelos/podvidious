import 'package:flutter/material.dart';
import 'package:podtube/app/application/models/video.dart';
import 'package:podtube/app/generated/translations.g.dart';
import 'package:podtube/app/presentation/global/utils/formats.dart';

/// Fila de un vídeo: miniatura con la duración, título, canal y antigüedad.
class VideoTile extends StatelessWidget {
  const VideoTile(this.video, {super.key, required this.onTap});

  final Video video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final published = video.published;

    return InkWell(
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
                spacing: 2,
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
                  if (published != null)
                    Text(formatTimeAgo(t, published), style: muted),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail(this.video);

  final Video video;

  static const _width = 144.0;
  static const _height = 81.0;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final colors = Theme.of(context).colorScheme;
    final url = video.thumbnail;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Icon(Icons.headphones, color: colors.onSurfaceVariant),
    );

    final badge = video.live
        ? t.global.live
        : video.upcoming
        ? t.global.upcoming
        : video.duration > Duration.zero
        ? formatDuration(video.duration)
        : null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: _width,
        height: _height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            url == null
                ? placeholder
                : Image.network(
                    url,
                    fit: BoxFit.cover,
                    // No hace falta decodificar más grande de lo que se ve.
                    cacheWidth:
                        (_width * MediaQuery.devicePixelRatioOf(context))
                            .round(),
                    errorBuilder: (_, _, _) => placeholder,
                  ),
            if (badge != null)
              Positioned(
                right: 4,
                bottom: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: video.live ? Colors.red.shade800 : Colors.black87,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    child: Text(
                      badge,
                      style: Theme.of(
                        context,
                      ).textTheme.labelSmall?.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
