import 'package:audio_service/audio_service.dart';
import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/core/failure/failure.dart';
import 'package:podtube/app/application/contracts/download_engine.dart';
import 'package:podtube/app/application/models/audio_quality.dart';
import 'package:podtube/app/application/models/download_task.dart';
import 'package:podtube/app/application/models/engine_versions.dart';

class FakeAudioHandler extends BaseAudioHandler {}

class FakeDownloadEngine implements DownloadEngine {
  @override
  Stream<DownloadTask> get tasks => const Stream.empty();

  @override
  Future<Either<Failure, int>> enqueue(
    String url,
    AudioQuality quality,
  ) async => Either.right(1);

  @override
  Future<String> audioDirectory() async => '';

  @override
  Future<Either<Failure, EngineVersions>> versions() async => Either.right(
    const EngineVersions(active: '2026.1.1', bundled: '2026.1.1'),
  );

  @override
  Future<Either<Failure, ({bool updated, String version})>> update() async =>
      Either.right((updated: false, version: '2026.1.1'));

  @override
  Future<void> restart() async {}
}
