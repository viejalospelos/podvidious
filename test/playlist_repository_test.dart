import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/session.dart';
import 'package:podvidious/app/infrastructure/gateways_imp/playlist_repository_impl.dart';

import 'fakes.dart';

const url = 'http://casa:3000';
const session = Session(token: 'tok', sessionId: 's', username: 'pepe');

PlaylistRepositoryImpl repository(RoutesAdapter adapter) =>
    PlaylistRepositoryImpl(
      client: (url) =>
          Dio(BaseOptions(baseUrl: url))..httpClientAdapter = adapter,
    );

void main() {
  test('lee las listas propias y las guardadas, por orden', () async {
    final adapter = RoutesAdapter({
      '/api/v1/auth/playlists': (
        200,
        [
          {
            'playlistId': 'PL1',
            'title': 'zumos',
            'videoCount': 3,
            'playlistThumbnail': '/vi/x/mqdefault.jpg',
            'videos': <Object>[],
          },
          {
            'playlistId': 'IVPL2',
            'title': 'Aceras',
            'videoCount': 1,
            'videos': [
              {
                'videoId': 'a',
                'title': 'Uno',
                'videoThumbnails': [
                  {'quality': 'medium', 'url': '/vi/a/mqdefault.jpg'},
                ],
              },
            ],
          },
        ],
      ),
    });

    final result = await repository(adapter).playlists(url, session);
    final lists = (result as Right).value;

    expect(lists.map((l) => l.title), ['Aceras', 'zumos']);
    expect(lists.first.thumbnail, '$url/vi/a/mqdefault.jpg');
    expect(lists.last.thumbnail, '$url/vi/x/mqdefault.jpg');
    expect(adapter.headers.single['Authorization'], 'Bearer tok');
  });

  test(
    'pide los vídeos con sesión y no marca los que van sin duración',
    () async {
      final adapter = RoutesAdapter({
        '/api/v1/auth/playlists/IVPL2': (
          200,
          {
            'videos': [
              {'videoId': 'a', 'title': 'Uno', 'lengthSeconds': 0},
            ],
          },
        ),
      });

      final result = await repository(
        adapter,
      ).videos(url, session, 'IVPL2', page: 2);
      final video = (result as Right).value.single;

      expect(adapter.requests.single.queryParameters, {'page': '2'});
      expect(video.unavailable, isFalse);
      expect(video.needsCheck, isTrue);
    },
  );

  test('un rechazo significa que la sesión ya no vale', () async {
    final adapter = RoutesAdapter({
      '/api/v1/auth/playlists': (403, {'error': 'Invalid scope'}),
    });

    final result = await repository(adapter).playlists(url, session);

    expect(
      ((result as Left).value as Failure).code,
      FailureCode.sessionExpired,
    );
  });

  test('crea una lista privada, añade vídeos y la borra', () async {
    final adapter = RoutesAdapter({
      '/api/v1/auth/playlists': (201, {'title': 't', 'playlistId': 'IVPL9'}),
      '/api/v1/auth/playlists/IVPL9/videos': (201, <String, Object>{}),
      '/api/v1/auth/playlists/IVPL9': (204, ''),
    });
    final lists = repository(adapter);

    final id = (await lists.create(url, session, 'Coche') as Right).value;
    await lists.addVideo(url, session, id, 'abc');
    final deleted = await lists.delete(url, session, id);

    expect(id, 'IVPL9');
    expect(deleted, isA<Right>());
    expect(adapter.methods, ['POST', 'POST', 'DELETE']);
    expect(adapter.bodies[0], {'title': 'Coche', 'privacy': 'private'});
    expect(adapter.bodies[1], {'videoId': 'abc'});
  });

  test('un token sin permiso de escritura se distingue', () async {
    final adapter = RoutesAdapter({
      '/api/v1/auth/playlists': (403, {'error': 'Invalid scope'}),
    });

    final result = await repository(adapter).create(url, session, 'Coche');

    expect(
      ((result as Left).value as Failure).code,
      FailureCode.missingPermission,
    );
  });
}
