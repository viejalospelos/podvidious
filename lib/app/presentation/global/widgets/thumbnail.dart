import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/providers.dart';

/// Miniatura de 16:9 con etiquetas encima.
class Thumbnail extends StatelessWidget {
  const Thumbnail({
    super.key,
    required this.url,
    this.placeholderIcon = Icons.headphones,
    this.overlays = const [],
    this.width = 144,
  });

  final String? url;
  final IconData placeholderIcon;

  /// Normalmente `Positioned`.
  final List<Widget> overlays;

  final double width;

  /// Para sustituir la imagen de red en los tests.
  @visibleForTesting
  static ImageProvider Function(String url)? debugProvider;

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
        height: width * 9 / 16,
        child: Stack(
          fit: StackFit.expand,
          children: [
            url == null
                ? placeholder
                : _NetworkThumbnail(
                    url: url,
                    // No hace falta decodificar más grande de lo que se ve.
                    cacheWidth: (width * MediaQuery.devicePixelRatioOf(context))
                        .round(),
                    placeholder: placeholder,
                  ),
            ...overlays,
          ],
        ),
      ),
    );
  }
}

/// Imagen de red que se recupera de un fallo: reintenta un par de veces y, si no
/// lo consigue, lo vuelve a intentar al volver a la pantalla.
class _NetworkThumbnail extends StatefulWidget {
  const _NetworkThumbnail({
    required this.url,
    required this.cacheWidth,
    required this.placeholder,
  });

  final String url;
  final int cacheWidth;
  final Widget placeholder;

  @override
  State<_NetworkThumbnail> createState() => _NetworkThumbnailState();
}

class _NetworkThumbnailState extends State<_NetworkThumbnail> {
  static const _delays = [
    Duration(seconds: 1),
    Duration(seconds: 4),
    Duration(seconds: 15),
  ];

  int _attempt = 0;
  int _retries = 0;
  bool _failed = false;
  bool _visible = true;
  Timer? _timer;

  ImageProvider get _provider => ResizeImage(
    Thumbnail.debugProvider?.call(widget.url) ?? NetworkImage(widget.url),
    width: widget.cacheWidth,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Las pestañas que no se ven tienen el `TickerMode` apagado.
    final visible = TickerMode.of(context);
    if (visible && !_visible && _failed) {
      _retries = 0;
      _retry();
    }
    _visible = visible;
  }

  @override
  void didUpdateWidget(_NetworkThumbnail old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) {
      _timer?.cancel();
      _retries = 0;
      _failed = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _retry() {
    _timer?.cancel();
    setState(() {
      _failed = false;
      _attempt++;
    });
  }

  void _onError(Object error) {
    if (_failed) return;
    _failed = true;
    debugPrint('Miniatura sin cargar (${widget.url}): $error');

    if (_retries < _delays.length) {
      _timer = Timer(_delays[_retries++], () {
        if (mounted) _retry();
      });
    }
  }

  @override
  Widget build(BuildContext context) => Image(
    key: ValueKey(_attempt),
    image: _provider,
    fit: BoxFit.cover,
    errorBuilder: (_, error, _) {
      _onError(error);
      return widget.placeholder;
    },
  );
}

/// Oscurece la miniatura de lo que se está escuchando, con un play mientras
/// suena y una pausa cuando está parado.
class PlayingOverlay extends ConsumerWidget {
  const PlayingOverlay({super.key});

  static const playingIcon = Icons.play_arrow_rounded;
  static const pausedIcon = Icons.pause_rounded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playing = ref.watch(isPlayingProvider).value ?? false;

    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black54,
        child: Icon(
          playing ? playingIcon : pausedIcon,
          color: Colors.white,
          size: 40,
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
