/// Un vídeo tal como lo lista la instancia.
class Video {
  const Video({
    required this.id,
    required this.title,
    required this.author,
    required this.authorId,
    required this.duration,
    this.thumbnail,
    this.published,
    this.live = false,
    this.upcoming = false,
    this.recorded = false,
  });

  final String id;
  final String title;
  final String author;
  final String authorId;
  final Duration duration;

  /// URL absoluta.
  final String? thumbnail;
  final DateTime? published;

  /// Directo en curso o estreno programado.
  final bool live;
  final bool upcoming;

  /// Directo ya terminado.
  final bool recorded;

  /// Solo se puede descargar lo que ya está subido entero. En los canales, lo
  /// que está en directo o programado llega sin marcar, pero sin duración.
  bool get playable => !live && !upcoming && duration > Duration.zero;
}
