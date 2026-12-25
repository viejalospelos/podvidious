import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/core/failure/failure.dart';
import 'package:podtube/app/application/services/engine_failure.dart';
import 'package:podtube/app/application/services/instance_url.dart';
import 'package:podtube/app/infrastructure/gateways_imp/instance_repository_impl.dart';

/// Responde con el estado y el JSON indicados para cada ruta.
class RoutesAdapter implements HttpClientAdapter {
  RoutesAdapter(this.routes);

  final Map<String, (int, Object)> routes;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final (status, body) = routes[options.uri.path]!;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

InstanceRepositoryImpl repository(Map<String, (int, Object)> routes) =>
    InstanceRepositoryImpl(
      client: (url) =>
          Dio(BaseOptions(baseUrl: url))
            ..httpClientAdapter = RoutesAdapter(routes),
    );

const stats = {
  'software': {'name': 'invidious', 'version': '2026.11.14'},
};

void main() {
  test('normaliza la URL de la instancia', () {
    expect(
      normalizeInstanceUrl(' 192.168.1.10:3004/ '),
      'http://192.168.1.10:3004',
    );
    expect(normalizeInstanceUrl('casa.local'), 'http://casa.local');
    expect(normalizeInstanceUrl('yewtu.be'), 'https://yewtu.be');
    expect(normalizeInstanceUrl('http://a.com/inv//'), 'http://a.com/inv');
    expect(normalizeInstanceUrl('ftp://a.com'), isNull);
    expect(normalizeInstanceUrl('dos palabras'), isNull);
    expect(normalizeInstanceUrl(''), isNull);
  });

  test('acepta un Invidious con la API abierta', () async {
    final result = await repository({
      '/api/v1/stats': (200, stats),
      '/api/v1/search': (200, <Object>[]),
    }).check('http://casa');

    expect((result as Right).value, '2026.11.14');
  });

  test('rechaza una instancia con la API cerrada', () async {
    final result = await repository({
      '/api/v1/stats': (200, stats),
      '/api/v1/search': (403, {'error': 'API disabled'}),
    }).check('http://casa');

    final failure = (result as Left).value as Failure;
    expect(failure.code, FailureCode.instanceError);
    expect(failure.detail, '403: API disabled');
  });

  test('traduce los códigos del motor de descarga', () {
    final hash = engineFailure('RuntimeError: PODTUBE_HASH:yt.whl');
    expect(hash.code, FailureCode.updateHashMismatch);
    expect(hash.detail, 'yt.whl');

    final other = engineFailure('ERROR: Video unavailable');
    expect(other.code, FailureCode.engine);
    expect(other.detail, 'ERROR: Video unavailable');
  });

  test('rechaza otro servidor', () async {
    final result = await repository({
      '/api/v1/stats': (200, {'ok': true}),
    }).check('http://casa');

    expect(((result as Left).value as Failure).code, FailureCode.notInvidious);
  });
}
