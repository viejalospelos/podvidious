import 'package:flutter/material.dart';

/// Miniatura de 16:9 con etiquetas encima.
class Thumbnail extends StatelessWidget {
  const Thumbnail({
    super.key,
    required this.url,
    this.placeholderIcon = Icons.headphones,
    this.overlays = const [],
  });

  final String? url;
  final IconData placeholderIcon;

  /// Normalmente `Positioned`.
  final List<Widget> overlays;

  static const width = 144.0;
  static const height = 81.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final url = this.url;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Icon(placeholderIcon, color: colors.onSurfaceVariant),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            url == null
                ? placeholder
                : Image.network(
                    url,
                    fit: BoxFit.cover,
                    // No hace falta decodificar más grande de lo que se ve.
                    cacheWidth: (width * MediaQuery.devicePixelRatioOf(context))
                        .round(),
                    errorBuilder: (_, _, _) => placeholder,
                  ),
            ...overlays,
          ],
        ),
      ),
    );
  }
}

/// Texto sobre fondo oscuro en la esquina inferior derecha de una miniatura.
class ThumbnailBadge extends StatelessWidget {
  const ThumbnailBadge(this.text, {super.key, this.color = Colors.black87});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Positioned(
    right: 4,
    bottom: 4,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        child: Text(
          text,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: Colors.white),
        ),
      ),
    ),
  );
}
