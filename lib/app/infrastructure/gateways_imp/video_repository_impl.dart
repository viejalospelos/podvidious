import 'package:dio/dio.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/contracts/video_repository.dart';
import 'package:podvidious/app/application/models/session.dart';
import 'package:podvidious/app/application/models/video.dart';
import 'package:podvidious/app/application/models/video_availability.dart';
import 'package:podvidious/app/application/services/members_only.dart';
import 'package:podvidious/app/infrastructure/services/http/http_client.dart';

class VideoRepositoryImpl implements VideoRepository {
  VideoRepositoryImpl({this.client = createDio});

  final Dio Function(String baseUrl) client;

  @override
  Future<Either<Failure, List<Video>>> popular(String instanceUrl) =>
      _videos(instanceUrl, '/api/v1/popular');

  @override
  Future<Either<Failure, List<Video>>> search(
    String instanceUrl,
    String query, {
    int page = 1,
  }) => _videos(instanceUrl, '/api/v1/search', {
    'q': query,
    'type': 'video',
    'page': page,
  });

  /// Cuántos vídeos del feed se piden cada vez.
  static const feedPageSize = 60;

  @override
  Future<Either<Failure, List<Video>>> feed(
    String instanceUrl,
    Session session, {
    int page = 1,
  }) async {
    final dio = client(instanceUrl);
    try {
      final data = (await dio.get<Object?>(
        '/api/v1/auth/feed',
        queryParameters: {'max_results': feedPageSize, 'page': page},
        options: authorization(session),
      )).data;
      if (data is! Map) {
        return Either.left(const Failure(FailureCode.notInvidious));
      }

      // La instancia aparta en `notifications` los que la cuenta no ha visto,
      // y ordena según sus preferencias: se juntan y se ordenan por fecha.
      final seen = <String>{};
      final videos = videosFromJson([
        ...?data['notifications'] as List?,
        ...?data['videos'] as List?,
      ], instanceUrl).where((video) => seen.add(video.id)).toList();
      DateTime date(Video video) => video.published ?? DateTime(0);
      videos.sort((a, b) => date(b).compareTo(date(a)));

      return Either.right(videos);
    } on DioException catch (e) {
      return Either.left(failureFromAuthorized(e));
    } finally {
      dio.close();
    }
  }

  @override
  Future<Either<Failure, VideoAvailability>> availability(
    String instanceUrl,
    String videoId,
  ) async {
    final dio = client(instanceUrl);
    try {
      final data = (await dio.get<Object?>(
        '/api/v1/videos/$videoId',
        queryParameters: {'fields': 'liveNow,isUpcoming,lengthSeconds'},
      )).data;
      // De algunos programados la instancia responde sin contenido.
      if (data == null || data == '') {
        return Either.right(VideoAvailability.upcoming);
      }
      if (data is! Map) {
        return Either.left(const Failure(FailureCode.notInvidious));
      }

      return Either.right(switch (data) {
        {'liveNow': true} => VideoAvailability.live,
        {'isUpcoming': true} => VideoAvailability.upcoming,
        {'lengthSeconds': final int seconds} when seconds > 0 =>
          VideoAvailability.available,
        _ => VideoAvailability.processing,
      });
    } on DioException catch (e) {
      // De lo que no se puede ver, la instancia responde con el error de
      // YouTube.
      final body = e.response?.data;
      final error = body is Map ? '${body['error']}' : '';
      if (isMembersOnlyError(error)) {
        return Either.right(VideoAvailability.membersOnly);
      }
      final scheduled = RegExp('will begin|Premieres', caseSensitive: false);
      return scheduled.hasMatch(error)
          ? Either.right(VideoAvailability.upcoming)
          : Either.left(failureFromDio(e));
    } finally {
      dio.close();
    }
  }

  Future<Either<Failure, List<Video>>> _videos(
    String instanceUrl,
    String path, [
    Map<String, dynamic>? parameters,
  ]) async {
    final dio = client(instanceUrl);
    try {
      final data = (await dio.get<Object?>(
        path,
        queryParameters: parameters,
      )).data;
      if (data is! List) {
        return Either.left(const Failure(FailureCode.notInvidious));
      }
      return Either.right(videosFromJson(data, instanceUrl));
    } on DioException catch (e) {
      return Either.left(failureFromDio(e));
    } finally {
      dio.close();
    }
  }
}

/// Lee una lista de vídeos de la API, ignorando lo que no lo sea (canales o
/// listas en una búsqueda).
List<Video> videosFromJson(
  List<Object?> items,
  String instanceUrl, {
  bool streams = false,
  bool partial = false,
}) => [
  for (final item in items)
    if (item case {'videoId': final String id, 'title': final String title})
      Video(
        id: id,
        title: title,
        author: item['author'] as String? ?? '',
        authorId: item['authorId'] as String? ?? '',
        duration: Duration(seconds: item['lengthSeconds'] as int? ?? 0),
        thumbnail: _thumbnail(item['videoThumbnails'], instanceUrl),
        published: _date(item['published']),
        views: item['viewCount'] as int?,
        live: item['liveNow'] == true,
        upcoming: item['isUpcoming'] == true,
        partial: partial || item['type'] == 'shortVideo',
        recorded:
            streams &&
            item['liveNow'] != true &&
            item['isUpcoming'] != true &&
            (item['lengthSeconds'] as int? ?? 0) > 0,
      ),
];

DateTime? _date(Object? seconds) => seconds is int && seconds > 0
    ? DateTime.fromMillisecondsSinceEpoch(seconds * 1000)
    : null;

/// La miniatura de 320x180. La instancia puede darla como ruta relativa.
String? _thumbnail(Object? thumbnails, String instanceUrl) {
  if (thumbnails is! List) return null;
  final all = thumbnails.whereType<Map<String, dynamic>>();
  final chosen =
      all.where((t) => t['quality'] == 'medium').firstOrNull ?? all.firstOrNull;
  final url = chosen?['url'] as String?;

  if (url == null) return null;
  return url.startsWith('/') ? '$instanceUrl$url' : url;
}
