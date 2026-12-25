import 'package:flutter/material.dart';
import 'package:podvidious/app/application/models/playlist.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/widgets/thumbnail.dart';

/// Fila de una lista, con el mismo aspecto que la de un vídeo.
class PlaylistTile extends StatelessWidget {
  const PlaylistTile(this.playlist, {super.key, required this.onTap});

  final Playlist playlist;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Thumbnail(
              url: playlist.thumbnail,
              placeholderIcon: Icons.playlist_play,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    playlist.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    t.global.videoCount(n: playlist.videoCount),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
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
