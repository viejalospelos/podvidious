import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/contracts/playlist_repository.dart';
import 'package:podvidious/app/application/models/session.dart';

/// Crea una lista privada con [videoIds], en ese orden. Devuelve cuántos no se
/// pudieron añadir: uno que falle no impide guardar los demás.
Future<Either<Failure, int>> saveAsPlaylist(
  PlaylistRepository repository,
  String instanceUrl,
  Session session, {
  required String title,
  required List<String> videoIds,
  void Function(int done)? onProgress,
}) async {
  final created = await repository.create(instanceUrl, session, title);

  switch (created) {
    case Left(value: final failure):
      return Either.left(failure);
    case Right(value: final playlistId):
      var failed = 0;
      // De uno en uno: la instancia los añade al final según llegan.
      for (final (index, videoId) in videoIds.indexed) {
        final added = await repository.addVideo(
          instanceUrl,
          session,
          playlistId,
          videoId,
        );
        if (added is Left) failed++;
        onProgress?.call(index + 1);
      }
      return Either.right(failed);
  }
}
