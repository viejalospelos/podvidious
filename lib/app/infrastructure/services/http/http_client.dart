import 'package:dio/dio.dart';
import 'package:podtube/app/core/failure/failure.dart';
import 'package:podtube/app/application/models/session.dart';

/// Cliente para una instancia de Invidious.
Dio createDio(String baseUrl) => Dio(
  BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
  ),
);

Failure failureFromDio(DioException error) {
  final status = error.response?.statusCode;
  if (status != null) {
    final data = error.response?.data;
    final detail = data is Map && data['error'] is String
        ? ': ${data['error']}'
        : '';
    return Failure(FailureCode.instanceError, '$status$detail');
  }
  return const Failure(FailureCode.instanceUnreachable);
}

/// Cabeceras de las rutas que exigen sesión.
Options authorization(Session session) => Options(
  contentType: Headers.jsonContentType,
  headers: {'Authorization': 'Bearer ${session.token}'},
);

/// Como [failureFromDio], para peticiones con sesión: un rechazo significa que
/// el token ya no vale.
Failure failureFromAuthorized(DioException error) {
  final status = error.response?.statusCode;
  return status == 401 || status == 403
      ? const Failure(FailureCode.sessionExpired)
      : failureFromDio(error);
}
