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
    final views = video.views ?? 0;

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
        : video.unavailable
        ? t.global.unavailable
        // En una lista parcial puede faltar sin que pase nada.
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
