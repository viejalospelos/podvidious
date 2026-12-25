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
}
