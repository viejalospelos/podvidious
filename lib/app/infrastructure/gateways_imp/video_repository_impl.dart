import 'package:dio/dio.dart';
import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/core/failure/failure.dart';
import 'package:podtube/app/application/contracts/video_repository.dart';
import 'package:podtube/app/application/models/video.dart';
import 'package:podtube/app/application/models/video_availability.dart';
import 'package:podtube/app/infrastructure/services/http/http_client.dart';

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
      // De lo programado, la instancia responde con el error de YouTube.
      final body = e.response?.data;
      final error = body is Map ? '${body['error']}' : '';
      return RegExp(
            'will begin|Premieres',
            caseSensitive: false,
          ).hasMatch(error)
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
        live: item['liveNow'] == true,
        upcoming: item['isUpcoming'] == true,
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
