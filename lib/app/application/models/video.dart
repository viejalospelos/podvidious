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
    this.views,
    this.live = false,
    this.upcoming = false,
    this.recorded = false,
    this.partial = false,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    final published = json['published'] as int?;
    return Video(
      id: json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String,
      authorId: json['authorId'] as String,
      duration: Duration(seconds: json['duration'] as int),
      thumbnail: json['thumbnail'] as String?,
      published: published == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(published),
      views: json['views'] as int?,
      recorded: json['recorded'] as bool? ?? false,
      partial: json['partial'] as bool? ?? false,
    );
  }

  final String id;
  final String title;
  final String author;
  final String authorId;
  final Duration duration;

  /// URL absoluta.
  final String? thumbnail;
  final DateTime? published;

  /// Visualizaciones según la instancia al pedir la lista.
  final int? views;

  /// Directo en curso o estreno programado.
  final bool live;
  final bool upcoming;

  /// Directo ya terminado.
  final bool recorded;

  /// Viene de Novedades o Populares, que no siempre traen la duración ni
  /// marcan los directos: la instancia los lee del RSS del canal.
  final bool partial;

  /// Seguro que todavía no se puede descargar. En los canales y el buscador, lo
  /// que está en directo o programado puede llegar sin marcar, pero sin
  /// duración; en una lista parcial eso no dice nada.
  bool get unavailable =>
      live || upcoming || (!partial && duration == Duration.zero);

  /// Antes de descargarlo hay que consultar su ficha. Los de miembros llegan en
  /// los canales como cualquier otro, pero con 0 visualizaciones.
  bool get needsCheck =>
      live || upcoming || duration == Duration.zero || (!partial && views == 0);

  /// El mismo vídeo sabiendo cuánto dura.
  Video withDuration(Duration duration) => Video(
    id: id,
    title: title,
    author: author,
    authorId: authorId,
    duration: duration,
    thumbnail: thumbnail,
    published: published,
    views: views,
    live: live,
    upcoming: upcoming,
    recorded: recorded,
    partial: partial,
  );

  /// Para guardarlo en la cola. Lo que está en directo o programado no llega
  /// ahí, así que esas marcas no se guardan.
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'authorId': authorId,
    'duration': duration.inSeconds,
    'thumbnail': thumbnail,
    'published': published?.millisecondsSinceEpoch,
    'views': views,
    'recorded': recorded,
    'partial': partial,
  };
}
