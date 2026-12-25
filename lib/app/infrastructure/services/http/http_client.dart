import 'package:dio/dio.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/session.dart';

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

/// Una petición que cambia algo de la cuenta.
Future<Either<Failure, Object?>> authorizedWrite(
  Dio dio,
  Future<Response<Object?>> Function(Dio dio) request,
) async {
  try {
    return Either.right((await request(dio)).data);
  } on DioException catch (e) {
    // Un token antiguo puede no tener permiso para escribir.
    final body = e.response?.data;
    final missing = body is Map && '${body['error']}' == 'Invalid scope';
    return Either.left(
      missing
          ? const Failure(FailureCode.missingPermission)
          : failureFromAuthorized(e),
    );
  } finally {
    dio.close();
  }
}
