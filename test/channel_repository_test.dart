import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/session.dart';
import 'package:podvidious/app/infrastructure/gateways_imp/channel_repository_impl.dart';

import 'fakes.dart';

const url = 'http://casa:3000';
const session = Session(token: 'tok', sessionId: 's', username: 'pepe');

ChannelRepositoryImpl repository(RoutesAdapter adapter) =>
    ChannelRepositoryImpl(
      client: (url) =>
          Dio(BaseOptions(baseUrl: url))..httpClientAdapter = adapter,
    );

void main() {
  test('pide las suscripciones con el token y las ordena', () async {
    final adapter = RoutesAdapter({
      '/api/v1/auth/subscriptions': (
        200,
        [
          {'author': 'zeta', 'authorId': 'z'},
          {'author': 'Alfa', 'authorId': 'a'},
        ],
      ),
    });

    final result = await repository(adapter).subscriptions(url, session);

    expect((result as Right).value.map((c) => c.name), ['Alfa', 'zeta']);
    expect(adapter.headers.single['Authorization'], 'Bearer tok');
  });

  test('un rechazo significa que la sesión ya no vale', () async {
    final adapter = RoutesAdapter({
      '/api/v1/auth/subscriptions': (403, {'error': 'Invalid signature'}),
    });

    final result = await repository(adapter).subscriptions(url, session);

    expect(
      ((result as Left).value as Failure).code,
      FailureCode.sessionExpired,
    );
  });

  test('pide los vídeos de un canal y la tanda siguiente', () async {
    final adapter = RoutesAdapter({
      '/api/v1/channels/UC1/videos': (
        200,
        {
          'videos': [
            {'videoId': 'a', 'title': 'Uno'},
          ],
          'continuation': 'abc+/=',
        },
      ),
    });
    final channels = repository(adapter);

    final first = (await channels.videos(url, 'UC1') as Right).value;
    await channels.videos(url, 'UC1', continuation: first.continuation);

    expect(first.videos.single.id, 'a');
    expect(adapter.requests.first.queryParameters, isEmpty);
    expect(adapter.requests.last.queryParameters['continuation'], 'abc+/=');
  });

  test('elige un avatar de tamaño suficiente', () async {
    final adapter = RoutesAdapter({
      '/api/v1/channels/UC1': (
        200,
        {
          'authorThumbnails': [
            {'width': 32, 'url': 'https://img/32'},
            {'width': 100, 'url': '/ggpht/100'},
            {'width': 512, 'url': 'https://img/512'},
          ],
        },
      ),
      '/api/v1/channels/UC2': (500, {'error': 'no'}),
    });
    final channels = repository(adapter);

    expect(await channels.avatar(url, 'UC1'), '$url/ggpht/100');
    expect(await channels.avatar(url, 'UC2'), isNull);
  });

  test('suscribirse y darse de baja', () async {
    final adapter = RoutesAdapter({
      '/api/v1/auth/subscriptions/UC1': (204, ''),
    });
    final channels = repository(adapter);

    final subscribed = await channels.subscribe(url, session, 'UC1');
    await channels.unsubscribe(url, session, 'UC1');

    expect(subscribed, isA<Right>());
    expect(adapter.methods, ['POST', 'DELETE']);
    expect(adapter.headers.last['Authorization'], 'Bearer tok');
  });
}
