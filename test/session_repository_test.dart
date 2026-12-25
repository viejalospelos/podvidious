import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/application/services/login_link.dart';
import 'package:podvidious/app/infrastructure/gateways_imp/session_repository_impl.dart';
import 'package:podvidious/app/infrastructure/services/storage/secure_store.dart';

class MemoryStore implements SecureStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// Apunta las peticiones y responde siempre con [status].
class RecordingAdapter implements HttpClientAdapter {
  RecordingAdapter([this.status = 200]);

  final int status;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString('[]', status);
  }

  @override
  void close({bool force = false}) {}
}

const json = {
  'session': 'v1:abc-_def=',
  'scopes': ['GET:feed'],
  'signature': 'firma+con/signos=',
};

/// Como lo construye Invidious: codifica el JSON y luego la query entera.
final link = Uri(
  scheme: 'podvidious',
  host: 'auth',
  queryParameters: {
    'token': Uri.encodeQueryComponent(jsonEncode(json)),
    'username': Uri.encodeComponent('pepe pérez'),
  },
);

void main() {
  late MemoryStore store;
  late RecordingAdapter adapter;
  late List<Uri> opened;

  SessionRepositoryImpl repository() => SessionRepositoryImpl(
    links: const Stream.empty(),
    openBrowser: (url) async {
      opened.add(url);
      return true;
    },
    store: store,
    client: (url) =>
        Dio(BaseOptions(baseUrl: url))..httpClientAdapter = adapter,
  );

  setUp(() {
    store = MemoryStore();
    adapter = RecordingAdapter();
    opened = [];
  });

  test('pide autorización con los permisos justos', () async {
    await repository().startLogin('http://casa:3000');

    final url = opened.single;
    expect(url.path, '/authorize_token');
    expect(url.queryParameters['callback_url'], 'podvidious://auth');
    expect(
      url.queryParameters['scopes'],
      'GET:feed,GET;POST;DELETE:subscriptions*,GET;POST;DELETE:playlists*,'
      'POST:tokens/unregister',
    );
  });

  test('el token se envía codificado, como espera Invidious', () {
    final session = sessionFromLink(link)!;

    expect(jsonDecode(Uri.decodeQueryComponent(session.token)), json);
    expect(session.sessionId, json['session']);
    expect(session.username, 'pepe pérez');
    expect(
      sessionFromLink(Uri.parse('podvidious://auth?token=basura')),
      isNull,
    );
    expect(sessionFromLink(Uri.parse('https://auth?token=x')), isNull);
  });

  test('ignora un enlace que no se ha pedido', () async {
    final sessions = repository();

    expect(await sessions.completeLogin('http://casa:3000', link), isNull);
    expect(await sessions.load(), isNull);
    expect(adapter.requests, isEmpty);
  });

  test('comprueba el token antes de guardarlo', () async {
    final sessions = repository();
    await sessions.startLogin('http://casa:3000');

    final result = await sessions.completeLogin('http://casa:3000', link);

    expect(result, isA<Right>());
    expect(adapter.requests.single.path, '/api/v1/auth/subscriptions');
    expect(
      adapter.requests.single.headers['Authorization'],
      'Bearer ${sessionFromLink(link)!.token}',
    );
    expect((await sessions.load())!.username, 'pepe pérez');
    // El mismo enlace no vale dos veces.
    expect(await sessions.completeLogin('http://casa:3000', link), isNull);
  });

  test('no guarda un token que la instancia rechaza', () async {
    adapter = RecordingAdapter(403);
    final sessions = repository();
    await sessions.startLogin('http://casa:3000');

    final result = await sessions.completeLogin('http://casa:3000', link);

    expect(result, isA<Left>());
    expect(await sessions.load(), isNull);
  });

  test('cerrar sesión revoca el token y lo borra', () async {
    final sessions = repository();
    await sessions.startLogin('http://casa:3000');
    await sessions.completeLogin('http://casa:3000', link);

    final revoked = await sessions.logout(
      'http://casa:3000',
      (await sessions.load())!,
    );

    expect(revoked, isTrue);
    expect(adapter.requests.last.path, '/api/v1/auth/tokens/unregister');
    expect(adapter.requests.last.data, {'session': json['session']});
    expect(await sessions.load(), isNull);
  });
}
