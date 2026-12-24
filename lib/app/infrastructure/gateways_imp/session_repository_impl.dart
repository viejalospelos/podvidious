import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/core/failure/failure.dart';
import 'package:podtube/app/application/contracts/session_repository.dart';
import 'package:podtube/app/application/models/session.dart';
import 'package:podtube/app/application/services/login_link.dart';
import 'package:podtube/app/infrastructure/services/http/http_client.dart';
import 'package:podtube/app/infrastructure/services/storage/secure_store.dart';

class SessionRepositoryImpl implements SessionRepository {
  SessionRepositoryImpl({
    required this.links,
    required this.openBrowser,
    this.store = const SecureStore(),
    this.client = createDio,
  });

  @override
  final Stream<Uri> links;
  final Future<bool> Function(Uri url) openBrowser;
  final SecureStore store;
  final Dio Function(String baseUrl) client;

  static const _session = 'session';

  /// Instancia a la que se ha pedido iniciar sesión. Sin esto, cualquier web
  /// podría meter un token ajeno con un enlace `podtube://`.
  static const _pending = 'pendingLogin';

  @override
  Future<Session?> load() async {
    try {
      final text = await store.read(_session);
      if (text == null) return null;
      return Session.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } catch (e) {
      debugPrint('No se pudo leer la sesión: $e');
      return null;
    }
  }

  @override
  Future<Either<Failure, void>> startLogin(String instanceUrl) async {
    await store.write(_pending, instanceUrl);
    var opened = false;
    try {
      opened = await openBrowser(authorizationUrl(instanceUrl));
    } catch (e) {
      debugPrint('No se pudo abrir el navegador: $e');
    }
    return opened
        ? Either.right(null)
        : Either.left(const Failure('No se pudo abrir el navegador.'));
  }

  @override
  Future<Either<Failure, Session>?> completeLogin(
    String instanceUrl,
    Uri link,
  ) async {
    if (await store.read(_pending) != instanceUrl) return null;

    final session = sessionFromLink(link);
    if (session == null) {
      return Either.left(
        const Failure('La instancia no devolvió un token válido.'),
      );
    }

    final dio = client(instanceUrl);
    try {
      await dio.get<Object?>(
        '/api/v1/auth/subscriptions',
        options: _authorization(session),
      );
    } on DioException catch (e) {
      return Either.left(failureFromDio(e));
    } finally {
      dio.close();
    }

    await store.write(_session, jsonEncode(session.toJson()));
    await store.delete(_pending);
    return Either.right(session);
  }

  @override
  Future<bool> logout(String instanceUrl, Session session) async {
    await store.delete(_session);

    final dio = client(instanceUrl);
    try {
      await dio.post<Object?>(
        '/api/v1/auth/tokens/unregister',
        data: {'session': session.sessionId},
        options: _authorization(session),
      );
      return true;
    } on DioException catch (e) {
      debugPrint('No se pudo revocar el token: $e');
      return false;
    } finally {
      dio.close();
    }
  }

  Options _authorization(Session session) => Options(
    contentType: Headers.jsonContentType,
    headers: {'Authorization': 'Bearer ${session.token}'},
  );
}
