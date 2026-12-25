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
  });

  final String id;
  final String title;
  final String author;
  final String authorId;
  final Duration duration;

  /// URL absoluta.
  final String? thumbnail;
  final DateTime? published;

  /// Directo en curso o estreno programado: no se pueden descargar.
  final bool live;
  final bool upcoming;
}
