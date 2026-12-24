/// Un audio ya descargado.
class Episode {
  const Episode({
    required this.id,
    required this.title,
    required this.author,
    required this.duration,
    required this.path,
    required this.ext,
    required this.codec,
    required this.bitrate,
    required this.size,
    required this.downloadedAt,
    required this.startupSeconds,
    required this.totalSeconds,
    this.thumbnail,
  });

  factory Episode.fromJson(Map<String, dynamic> json) => Episode(
    id: json['id'] as String,
    title: json['title'] as String,
    author: json['author'] as String,
    duration: Duration(seconds: json['duration'] as int),
    path: json['path'] as String,
    ext: json['ext'] as String,
    codec: json['codec'] as String,
    bitrate: (json['bitrate'] as num).round(),
    size: json['size'] as int,
    downloadedAt: json['downloadedAt'] as int,
    startupSeconds: (json['startupSeconds'] as num).toDouble(),
    totalSeconds: (json['totalSeconds'] as num).toDouble(),
    thumbnail: json['thumbnail'] as String?,
  );

  final String id;
  final String title;
  final String author;
  final Duration duration;
  final String path;
  final String ext;
  final String codec;

  /// kbps reales del formato descargado.
  final int bitrate;
  final int size;
  final int downloadedAt;
  final double startupSeconds;
  final double totalSeconds;
  final String? thumbnail;
}
