import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/contracts/download_engine.dart';
import 'package:podvidious/app/application/models/audio_quality.dart';
import 'package:podvidious/app/application/models/audio_variant.dart';
import 'package:podvidious/app/application/models/download_task.dart';
import 'package:podvidious/app/application/models/engine_versions.dart';
import 'package:podvidious/app/application/services/engine_failure.dart';

/// Motor nativo: Kotlin + yt-dlp con Chaquopy.
class DownloadEngineImpl implements DownloadEngine {
  static const _methods = MethodChannel('podvidious/engine');
  static const _events = EventChannel('podvidious/downloads');

  @override
  late final Stream<DownloadTask> tasks = _events.receiveBroadcastStream().map(
    (event) => DownloadTask.fromMap(event as Map<Object?, Object?>),
  );

  @override
  Future<Either<Failure, int>> enqueue(
    String url,
    AudioQuality quality,
    AudioVariant variant,
  ) => _guard(
    () async => (await _methods.invokeMethod<int>('enqueue', {
      'url': url,
      'quality': quality.name,
      'variant': variant.name,
    }))!,
  );

  @override
  Future<void> cancel(int taskId) =>
      _methods.invokeMethod<void>('cancel', {'id': taskId});

  @override
  Future<String> audioDirectory() async =>
      (await _methods.invokeMethod<String>('audioDir'))!;

  @override
  Future<Either<Failure, EngineVersions>> versions() =>
      _guard(() async => EngineVersions.fromJson(await _json('versions')));

  @override
  Future<Either<Failure, ({bool updated, String version})>> update() =>
      _guard(() async {
        final json = await _json('update');
        return (
          updated: json['updated'] as bool,
          version: json['version'] as String,
        );
      });

  @override
  Future<void> setNotificationLanguage(String? code) =>
      _methods.invokeMethod<void>('setLanguage', {'code': code});

  @override
  Future<void> restart() => _methods.invokeMethod<void>('restart');

  Future<Map<String, dynamic>> _json(String method) async =>
      jsonDecode((await _methods.invokeMethod<String>(method))!)
          as Map<String, dynamic>;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Either.right(await call());
    } on PlatformException catch (e) {
      return Either.left(engineFailure(e.message ?? e.code));
    }
  }
}
