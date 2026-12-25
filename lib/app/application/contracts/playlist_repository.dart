import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/playlist.dart';
import 'package:podvidious/app/application/models/session.dart';
import 'package:podvidious/app/application/models/video.dart';

abstract class PlaylistRepository {
  /// Las listas de la cuenta, por orden alfabético.
  Future<Either<Failure, List<Playlist>>> playlists(
    String instanceUrl,
    Session session,
  );

  /// Vídeos de una lista, en su orden. Las páginas empiezan en 1 y se pueden
  /// solapar; cuando no traen nada nuevo es que no hay más.
  Future<Either<Failure, List<Video>>> videos(
    String instanceUrl,
    Session session,
    String playlistId, {
    int page = 1,
  });

  /// Crea una lista privada y vacía. Devuelve su id.
  Future<Either<Failure, String>> create(
    String instanceUrl,
    Session session,
    String title,
  );

  /// Añade un vídeo al final de una lista.
  Future<Either<Failure, void>> addVideo(
    String instanceUrl,
    Session session,
    String playlistId,
    String videoId,
  );

  Future<Either<Failure, void>> delete(
    String instanceUrl,
    Session session,
    String playlistId,
  );
}
