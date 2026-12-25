import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/contracts/channel_repository.dart';
import 'package:podvidious/app/application/models/channel.dart';
import 'package:podvidious/app/application/models/session.dart';
import 'package:podvidious/app/application/models/video_page.dart';
import 'package:podvidious/app/application/services/channel_timeline.dart';
import 'package:podvidious/app/infrastructure/gateways_imp/video_repository_impl.dart';
import 'package:podvidious/app/infrastructure/services/http/http_client.dart';

class ChannelRepositoryImpl implements ChannelRepository {
  ChannelRepositoryImpl({this.client = createDio});

  final Dio Function(String baseUrl) client;

  @override
  Future<Either<Failure, List<Channel>>> subscriptions(
    String instanceUrl,
    Session session,
  ) async {
    final dio = client(instanceUrl);
    try {
      final data = (await dio.get<Object?>(
        '/api/v1/auth/subscriptions',
        options: authorization(session),
      )).data;
      if (data is! List) {
        return Either.left(const Failure(FailureCode.notInvidious));
      }

      final channels = [
        for (final item in data)
          if (item case {
            'authorId': final String id,
            'author': final String name,
          })
            Channel(id: id, name: name),
      ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return Either.right(channels);
    } on DioException catch (e) {
      return Either.left(failureFromAuthorized(e));
    } finally {
      dio.close();
    }
  }

  @override
  Future<Either<Failure, void>> subscribe(
    String instanceUrl,
    Session session,
    String channelId,
  ) => authorizedWrite(
    client(instanceUrl),
    (dio) => dio.post<Object?>(
      '/api/v1/auth/subscriptions/$channelId',
      options: authorization(session),
    ),
  );

  @override
  Future<Either<Failure, void>> unsubscribe(
    String instanceUrl,
    Session session,
    String channelId,
  ) => authorizedWrite(
    client(instanceUrl),
    (dio) => dio.delete<Object?>(
      '/api/v1/auth/subscriptions/$channelId',
      options: authorization(session),
    ),
  );

  @override
  Future<Either<Failure, VideoPage>> videos(
    String instanceUrl,
    String channelId, {
    ChannelSource source = ChannelSource.videos,
    String? continuation,
  }) async {
    final dio = client(instanceUrl);
    try {
      final data = (await dio.get<Object?>(
        '/api/v1/channels/$channelId/${source.name}',
        queryParameters: {'continuation': ?continuation},
      )).data;
      if (data is! Map || data['videos'] is! List) {
        return Either.left(const Failure(FailureCode.notInvidious));
      }

      return Either.right(
        VideoPage(
          videosFromJson(
            data['videos'] as List,
            instanceUrl,
            streams: source == ChannelSource.streams,
          ),
          continuation: data['continuation'] as String?,
        ),
      );
    } on DioException catch (e) {
      return Either.left(failureFromDio(e));
    } finally {
      dio.close();
    }
  }

  @override
  Future<String?> avatar(String instanceUrl, String channelId) async {
    final dio = client(instanceUrl);
    try {
      final data = (await dio.get<Object?>('/api/v1/channels/$channelId')).data;
      final thumbnails = data is Map ? data['authorThumbnails'] : null;
      if (thumbnails is! List) return null;

      // El primero de al menos 100 px: suficiente para el círculo.
      final all = thumbnails.whereType<Map<String, dynamic>>();
      final chosen =
          all.where((t) => (t['width'] as int? ?? 0) >= 100).firstOrNull ??
          all.lastOrNull;
      final url = chosen?['url'] as String?;

      if (url == null) return null;
      return url.startsWith('/') && !url.startsWith('//')
          ? '$instanceUrl$url'
          : url;
    } on DioException catch (e) {
      debugPrint('Sin avatar para $channelId: $e');
      return null;
    } finally {
      dio.close();
    }
  }
}
