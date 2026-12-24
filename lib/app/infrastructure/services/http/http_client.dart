import 'package:dio/dio.dart';
import 'package:podtube/app/core/failure/failure.dart';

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
    return Failure('La instancia respondió con el error $status$detail');
  }
  return const Failure(
    'No se pudo conectar con la instancia. Si estás fuera de casa, '
    'comprueba la VPN.',
  );
}
