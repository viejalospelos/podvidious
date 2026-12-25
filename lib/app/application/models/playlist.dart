/// Una lista de la cuenta: creada en Invidious o guardada de YouTube.
class Playlist {
  const Playlist({
    required this.id,
    required this.title,
    required this.videoCount,
    this.thumbnail,
  });

  final String id;
  final String title;
  final int videoCount;

  /// URL absoluta.
  final String? thumbnail;
}
