import 'package:dio/dio.dart';
import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/core/failure/failure.dart';
import 'package:podtube/app/application/contracts/instance_repository.dart';
import 'package:podtube/app/infrastructure/services/http/http_client.dart';

class InstanceRepositoryImpl implements InstanceRepository {
  InstanceRepositoryImpl({this.client = createDio});

  final Dio Function(String baseUrl) client;

  static const _notInvidious = Failure('Esa dirección no es un Invidious.');

  @override
  Future<Either<Failure, String>> check(String instanceUrl) async {
    final dio = client(instanceUrl);
    try {
      final stats = (await dio.get<Object?>('/api/v1/stats')).data;
      final software = stats is Map ? stats['software'] : null;
      if (software is! Map || software['name'] != 'invidious') {
        return Either.left(_notInvidious);
      }

      // `stats` responde aunque la API esté cerrada: hace falta una llamada real.
      final search = (await dio.get<Object?>(
        '/api/v1/search',
        queryParameters: {'q': 'podcast', 'type': 'video'},
      )).data;
      if (search is! List) return Either.left(_notInvidious);

      return Either.right('${software['version']}');
    } on DioException catch (e) {
      return Either.left(failureFromDio(e));
    } finally {
      dio.close();
    }
  }
}
