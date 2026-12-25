import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/audio_quality.dart';
import 'package:podvidious/app/application/models/audio_variant.dart';
import 'package:podvidious/app/application/models/download_task.dart';
import 'package:podvidious/app/application/models/engine_versions.dart';

abstract class DownloadEngine {
  /// Cambios de cada descarga. Al suscribirse llega el estado actual.
  Stream<DownloadTask> get tasks;

  /// Encola una descarga y devuelve el id de su tarea.
  Future<Either<Failure, int>> enqueue(
    String url,
    AudioQuality quality,
    AudioVariant variant,
  );

  /// Abandona una tarea, esté esperando o descargando.
  Future<void> cancel(int taskId);

  Future<String> audioDirectory();

  Future<Either<Failure, EngineVersions>> versions();

  /// Descarga la última versión de yt-dlp. Devuelve si había una nueva y cuál.
  Future<Either<Failure, ({bool updated, String version})>> update();

  /// Idioma de las notificaciones de descarga; `null` sigue al móvil.
  Future<void> setNotificationLanguage(String? code);

  /// Reinicia la app para cargar la versión descargada.
  Future<void> restart();
}
