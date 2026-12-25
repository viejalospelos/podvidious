import 'package:dio/dio.dart';
import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/core/failure/failure.dart';
import 'package:podtube/app/application/contracts/playlist_repository.dart';
import 'package:podtube/app/application/models/playlist.dart';
import 'package:podtube/app/application/models/session.dart';
import 'package:podtube/app/application/models/video.dart';
import 'package:podtube/app/infrastructure/gateways_imp/video_repository_impl.dart';
import 'package:podtube/app/infrastructure/services/http/http_client.dart';

class PlaylistRepositoryImpl implements PlaylistRepository {
  PlaylistRepositoryImpl({this.client = createDio});

  final Dio Function(String baseUrl) client;

  static const _invalid = Failure(FailureCode.notInvidious);

  @override
  Future<Either<Failure, List<Playlist>>> playlists(
    String instanceUrl,
    Session session,
  ) async {
    final dio = client(instanceUrl);
    try {
      final data = (await dio.get<Object?>(
        '/api/v1/auth/playlists',
        options: authorization(session),
      )).data;
      if (data is! List) return Either.left(_invalid);

      final playlists = [
        for (final item in data)
          if (item case {
            'playlistId': final String id,
            'title': final String title,
          })
            Playlist(
              id: id,
              title: title,
              videoCount: item['videoCount'] as int? ?? 0,
              thumbnail: _thumbnail(item, instanceUrl),
            ),
      ]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      return Either.right(playlists);
    } on DioException catch (e) {
      return Either.left(failureFromAuthorized(e));
    } finally {
      dio.close();
    }
  }

  @override
  Future<Either<Failure, List<Video>>> videos(
    String instanceUrl,
    Session session,
    String playlistId, {
    int page = 1,
  }) async {
    final dio = client(instanceUrl);
    try {
      // Con sesión, para poder ver las privadas.
      final data = (await dio.get<Object?>(
        '/api/v1/auth/playlists/$playlistId',
        queryParameters: {'page': page},
        options: authorization(session),
      )).data;
      if (data is! Map || data['videos'] is! List) {
        return Either.left(_invalid);
      }

      return Either.right(
        videosFromJson(
          data['videos'] as List,
          instanceUrl,
          // Ni fecha ni visitas, y la duración guardada puede faltar.
          partial: true,
        ),
      );
    } on DioException catch (e) {
      return Either.left(failureFromAuthorized(e));
    } finally {
      dio.close();
    }
  }

  /// La miniatura de la lista o, si no la da, la de su primer vídeo.
  String? _thumbnail(Map<dynamic, dynamic> item, String instanceUrl) {
    final own = item['playlistThumbnail'];
    if (own is String && own.isNotEmpty) {
      return own.startsWith('/') ? '$instanceUrl$own' : own;
    }
    final videos = item['videos'];
    if (videos is! List) return null;
    return videosFromJson(
      videos.take(1).toList(),
      instanceUrl,
    ).firstOrNull?.thumbnail;
  }
}
