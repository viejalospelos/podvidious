import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/audio_quality.dart';
import 'package:podvidious/app/application/models/audio_variant.dart';
import 'package:podvidious/app/application/models/download_task.dart';
import 'package:podvidious/app/infrastructure/gateways_imp/download_engine_impl.dart';

const methods = MethodChannel('podvidious/engine');
const events = EventChannel('podvidious/downloads');

const episode = {
  'id': 'abc',
  'title': 'Uno',
  'author': 'Canal',
  'duration': 65,
  'path': '/audio/abc.m4a',
  'ext': 'm4a',
  'codec': 'mp4a.40.2',
  'bitrate': 129.475,
  'size': 1000,
  'thumbnail': null,
  'downloadedAt': 1,
  'startupSeconds': 2,
  'totalSeconds': 3.5,
};

Map<String, Object?> task(String status, {String? error, String? episode}) => {
  'id': 1,
  'url': 'https://youtu.be/abc',
  'status': status,
  'downloaded': 25,
  'total': 100,
  'title': 'Uno',
  'error': error,
  'episode': episode,
};

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  final calls = <MethodCall>[];
  late Object? Function(MethodCall call) answer;

  setUp(() {
    calls.clear();
    messenger.setMockMethodCallHandler(methods, (call) async {
      calls.add(call);
      return answer(call);
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(methods, null));

  test('encola con la calidad y avisa del idioma', () async {
    answer = (call) => call.method == 'enqueue' ? 7 : null;
    final engine = DownloadEngineImpl();

    final id = await engine.enqueue(
      'https://youtu.be/abc',
      AudioQuality.low,
      AudioVariant.leveled,
    );
    await engine.cancel(7);
    await engine.setNotificationLanguage('en');

    expect((id as Right).value, 7);
    expect(calls.first.arguments, {
      'url': 'https://youtu.be/abc',
      'quality': 'low',
      'variant': 'leveled',
    });
    expect(calls[1].arguments, {'id': 7});
    expect(calls.last.method, 'setLanguage');
    expect(calls.last.arguments, {'code': 'en'});
  });

  test('lee las versiones y el resultado de actualizar', () async {
    answer = (call) => jsonEncode(
      call.method == 'versions'
          ? {'active': '2', 'bundled': '1', 'pending': null}
          : {'updated': true, 'version': '3'},
    );
    final engine = DownloadEngineImpl();

    final versions = (await engine.versions() as Right).value;
    final update = (await engine.update() as Right).value;

    expect(
      (versions.active, versions.bundled, versions.pending),
      ('2', '1', null),
    );
    expect((update.updated, update.version), (true, '3'));
  });

  test('un error de Python llega con su código', () async {
    answer = (_) => throw PlatformException(
      code: 'python',
      message: 'RuntimeError: PODVIDIOUS_NO_EJS_VERSION',
    );

    final result = await DownloadEngineImpl().update();

    expect(
      ((result as Left).value as Failure).code,
      FailureCode.updateNoEjsVersion,
    );
  });

  test('convierte los eventos de las descargas', () async {
    messenger.setMockStreamHandler(
      events,
      MockStreamHandler.inline(
        onListen: (_, sink) {
          sink.success(task('downloading'));
          sink.success(task('done', episode: jsonEncode(episode)));
          sink.success(task('error', error: 'PODVIDIOUS_PLAYLIST'));
        },
      ),
    );
    addTearDown(() => messenger.setMockStreamHandler(events, null));

    final tasks = await DownloadEngineImpl().tasks.take(3).toList();

    expect(tasks[0].status, DownloadStatus.downloading);
    expect(tasks[0].progress, 0.25);
    expect(tasks[1].episode!.duration, const Duration(seconds: 65));
    expect(tasks[1].episode!.bitrate, 129);
    expect(tasks[2].failure!.code, FailureCode.playlistUrl);
  });
}
