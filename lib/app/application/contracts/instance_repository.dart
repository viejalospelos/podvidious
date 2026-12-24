import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/core/failure/failure.dart';

abstract class InstanceRepository {
  /// Comprueba que hay un Invidious con la API abierta y devuelve su versión.
  Future<Either<Failure, String>> check(String instanceUrl);
}
