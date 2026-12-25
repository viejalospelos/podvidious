import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/session.dart';
import 'package:podvidious/app/application/models/video.dart';
import 'package:podvidious/app/application/models/video_availability.dart';

abstract class VideoRepository {
  Future<Either<Failure, List<Video>>> popular(String instanceUrl);

  /// Vídeos de los canales suscritos, del más reciente al más antiguo. Las
  /// páginas empiezan en 1.
  Future<Either<Failure, List<Video>>> feed(
    String instanceUrl,
    Session session, {
    int page = 1,
  });

  /// Consulta la ficha del vídeo para saber si se puede descargar.
  Future<Either<Failure, VideoAvailability>> availability(
    String instanceUrl,
    String videoId,
  );

  /// Las páginas empiezan en 1. Una lista vacía indica que no hay más.
  Future<Either<Failure, List<Video>>> search(
    String instanceUrl,
    String query, {
    int page = 1,
  });
}
