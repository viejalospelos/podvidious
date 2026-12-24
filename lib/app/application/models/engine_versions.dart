/// Versiones de yt-dlp: la que está cargada, la del APK y la que espera un reinicio.
class EngineVersions {
  const EngineVersions({
    required this.active,
    required this.bundled,
    this.pending,
  });

  factory EngineVersions.fromJson(Map<String, dynamic> json) => EngineVersions(
    active: json['active'] as String,
    bundled: json['bundled'] as String,
    pending: json['pending'] as String?,
  );

  final String active;
  final String bundled;
  final String? pending;
}
