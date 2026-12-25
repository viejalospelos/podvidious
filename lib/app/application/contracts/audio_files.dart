/// Los archivos descargados. Cada vídeo tiene los suyos: `<id>.<extensión>`.
abstract class AudioFiles {
  Future<bool> exists(String path);
  Future<void> delete(String videoId);

  /// Borra todo menos lo de [videoIds].
  Future<void> deleteAllExcept(Set<String> videoIds);
}
