import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/core/failure/failure.dart';
import 'package:podtube/app/application/contracts/download_engine.dart';
import 'package:podtube/app/application/contracts/instance_repository.dart';
import 'package:podtube/app/application/contracts/session_repository.dart';
import 'package:podtube/app/application/models/session.dart';
import 'package:podtube/app/application/contracts/settings_repository.dart';
import 'package:podtube/app/application/models/app_settings.dart';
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

  String? language = 'sin cambiar';

  @override
  Future<void> setNotificationLanguage(String? code) async => language = code;

  @override
  Future<void> restart() async {}
}

class FakeSettingsRepository implements SettingsRepository {
  AppSettings saved = const AppSettings();

  @override
  Future<AppSettings> load() async => saved;

  @override
  Future<void> save(AppSettings settings) async => saved = settings;
}

class FakeInstanceRepository implements InstanceRepository {
  FakeInstanceRepository({this.error});

  final FailureCode? error;
  final checked = <String>[];

  @override
  Future<Either<Failure, String>> check(String instanceUrl) async {
    checked.add(instanceUrl);
    return error == null
        ? Either.right('2026.1.1')
        : Either.left(Failure(error!));
  }
}

class FakeSessionRepository implements SessionRepository {
  final incoming = StreamController<Uri>.broadcast();
  String? started;

  @override
  Stream<Uri> get links => incoming.stream;

  @override
  Future<Session?> load() async => null;

  @override
  Future<Either<Failure, void>> startLogin(String instanceUrl) async {
    started = instanceUrl;
    return Either.right(null);
  }

  @override
  Future<Either<Failure, Session>?> completeLogin(
    String instanceUrl,
    Uri link,
  ) async =>
      Either.right(const Session(token: 't', sessionId: 's', username: 'pepe'));

  @override
  Future<bool> logout(String instanceUrl, Session session) async => true;
}
