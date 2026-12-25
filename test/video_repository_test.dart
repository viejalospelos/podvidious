import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/core/failure/failure.dart';
import 'package:podtube/app/application/models/video_availability.dart';
import 'package:podtube/app/generated/translations.g.dart';
import 'package:podtube/app/infrastructure/gateways_imp/video_repository_impl.dart';
import 'package:podtube/app/presentation/global/utils/formats.dart';

import 'fakes.dart';

const url = 'http://casa:3000';

VideoRepositoryImpl repository(RoutesAdapter adapter) => VideoRepositoryImpl(
  client: (url) => Dio(BaseOptions(baseUrl: url))..httpClientAdapter = adapter,
);

Failure failureOf(Either<Failure, Object> result) => (result as Left).value;

void main() {
  test('pide Populares y la página de búsqueda indicada', () async {
    final adapter = RoutesAdapter({
      '/api/v1/popular': (
        200,
        [
          {'videoId': 'a', 'title': 'Uno'},
        ],
      ),
      '/api/v1/search': (200, <Object>[]),
    });

    final popular = await repository(adapter).popular(url);
    await repository(adapter).search(url, 'café y té', page: 3);

    expect((popular as Right).value.single.id, 'a');
    expect(adapter.requests.last.queryParameters, {
      'q': 'café y té',
      'type': 'video',
      'page': '3',
    });
  });

  test('traduce los errores de la instancia', () async {
    final adapter = RoutesAdapter({
      '/api/v1/popular': (403, {'error': 'Disabled'}),
      '/api/v1/search': (200, {'inesperado': true}),
    });

    final popular = failureOf(await repository(adapter).popular(url));
    final search = failureOf(await repository(adapter).search(url, 'x'));

    expect(popular.code, FailureCode.instanceError);
    expect(popular.detail, '403: Disabled');
    expect(search.code, FailureCode.notInvidious);
  });

  test('averigua por qué no está disponible', () async {
    Future<Object?> ask((int, Object) response) async {
      final result = await repository(
        RoutesAdapter({'/api/v1/videos/x': response}),
      ).availability(url, 'x');
      return (result as dynamic).value;
    }

    expect(await ask((200, {'liveNow': true})), VideoAvailability.live);
    expect(await ask((200, {'isUpcoming': true})), VideoAvailability.upcoming);
    expect(
      await ask((200, {'lengthSeconds': 0})),
      VideoAvailability.processing,
    );
    expect(await ask((200, {'lengthSeconds': 9})), VideoAvailability.available);
    expect(
      await ask((500, {'error': 'This live event will begin in 2 days.'})),
      VideoAvailability.upcoming,
    );
    expect(await ask((500, {'error': 'otra cosa'})), isA<Failure>());
  });

  test('duraciones', () {
    expect(formatDuration(const Duration(seconds: 65)), '1:05');
    expect(
      formatDuration(const Duration(hours: 2, minutes: 3, seconds: 4)),
      '2:03:04',
    );
  });

  test('lee los vídeos y completa las miniaturas relativas', () {
    final videos = videosFromJson([
      {
        'type': 'shortVideo',
        'videoId': 'abc',
        'title': 'Uno',
        'author': 'Canal',
        'lengthSeconds': 65,
        'published': 1798000000,
        'videoThumbnails': [
          {'quality': 'high', 'url': '/vi/abc/hqdefault.jpg'},
          {'quality': 'medium', 'url': '/vi/abc/mqdefault.jpg'},
        ],
      },
      {'type': 'channel', 'author': 'No es un vídeo'},
      {'videoId': 'live', 'title': 'Dos', 'liveNow': true, 'published': 0},
    ], 'http://casa:3000');

    expect(videos.map((v) => v.id), ['abc', 'live']);
    expect(videos.first.thumbnail, 'http://casa:3000/vi/abc/mqdefault.jpg');
    expect(videos.first.duration, const Duration(seconds: 65));
    expect(videos.last.live, isTrue);
    expect(videos.last.published, isNull);
  });

  test('antigüedad en los dos idiomas', () {
    final now = DateTime(2026, 12, 25, 12);
    String ago(AppLocale locale, Duration elapsed) =>
        formatTimeAgo(locale.buildSync(), now.subtract(elapsed), now: now);

    expect(ago(AppLocale.es, const Duration(hours: 1)), 'hace 1 hora');
    expect(ago(AppLocale.es, const Duration(days: 14)), 'hace 2 semanas');
    expect(ago(AppLocale.en, const Duration(days: 400)), '1 year ago');
    expect(ago(AppLocale.en, const Duration(seconds: 5)), '1 minute ago');
  });
}
