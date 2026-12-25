import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/core/failure/failure.dart';
import 'package:podtube/app/application/models/video.dart';

abstract class VideoRepository {
  Future<Either<Failure, List<Video>>> popular(String instanceUrl);

  /// Las páginas empiezan en 1. Una lista vacía indica que no hay más.
  Future<Either<Failure, List<Video>>> search(
    String instanceUrl,
    String query, {
    int page = 1,
  });
}
