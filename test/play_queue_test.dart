import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/audio_quality.dart';
import 'package:podvidious/app/application/models/audio_variant.dart';
import 'package:podvidious/app/application/models/queue_item.dart';
import 'package:podvidious/app/application/services/play_queue.dart';
import 'package:podvidious/app/infrastructure/services/audio/audio_playback_impl.dart';

import 'fakes.dart';

void main() {
  late FakeDownloadEngine engine;
  late FakeQueueRepository repository;
  late FakeAudioFiles files;
  late FakeAudioHandler audio;
  late PlayQueue queue;

  setUp(() {
    engine = FakeDownloadEngine();
    repository = FakeQueueRepository();
    files = FakeAudioFiles();
    audio = FakeAudioHandler();
    queue = PlayQueue(
      repository: repository,
      engine: engine,
      files: files,
      playback: AudioPlaybackImpl(audio),
      preferences: () => (AudioQuality.low, AudioVariant.leveled),
    );
  });
  tearDown(() => queue.dispose());

  List<String> ids() => [for (final item in queue.state.items) item.id];
  Future<void> settle() => pumpEventQueue();

  test('«Reproducir» descarga y suena al terminar', () async {
    await queue.playNow(video('a'));
    expect(engine.enqueued, [('a', AudioQuality.low, AudioVariant.leveled)]);
    expect(queue.state.pendingId, 'a');
    expect(queue.state.downloading, {'a': null});

    engine.advance(1, 40);
    expect(queue.state.downloading['a'], 0.4);

    engine.complete(1);
    await settle();

    expect(audio.played, ['a']);
    expect(queue.state.pendingId, isNull);
    expect(queue.state.downloading, isEmpty);
    expect(repository.items.single.audio!.path, '/audio/a.m4a');
  });

  test('«Reproducir» sustituye la cola, cancela y borra lo anterior', () async {
    await queue.add(video('x'));
    await queue.add(video('y'));
    await queue.playNow(video('a'));

    await queue.playNow(video('b'));

    expect(ids(), ['b']);
    // La que bajaba en segundo plano y la del «Reproducir» anterior.
    expect(engine.cancelled, [1, 2]);
    expect(files.kept.last, {'b'});
    expect(queue.state.pendingId, 'b');
  });

  test('lo ya descargado suena al momento y no se borra', () async {
    repository.items = [QueueItem(video('a'), audio: audioFile('a'))];

    await queue.playNow(video('a'));

    expect(engine.enqueued, isEmpty);
    expect(audio.played, ['a']);
    expect(files.kept.last, {'a'});
  });

  test('«Añadir a la cola» va al final, sin repetir ni reproducir', () async {
    expect(await queue.add(video('a')), isTrue);
    expect(await queue.add(video('b')), isTrue);
    expect(await queue.add(video('a')), isFalse);

    expect(ids(), ['a', 'b']);
    expect(audio.played, isEmpty);
    expect(queue.state.pendingId, isNull);
  });

  test('saltar a un elemento no vacía la cola', () async {
    await queue.add(video('a'));
    await queue.add(video('b'));

    await queue.playItem('a');
    await queue.playItem('b');

    expect(ids(), ['a', 'b']);
    // Solo interesa el último: la descarga anterior se abandona.
    expect(engine.cancelled, [1]);
    expect(queue.state.pendingId, 'b');
  });

  test('quitar lo que suena lo para y borra su archivo', () async {
    repository.items = [
      QueueItem(video('a'), audio: audioFile('a')),
      QueueItem(video('b')),
    ];
    await queue.playItem('a');

    await queue.remove('a');

    expect(ids(), ['b']);
    expect(audio.mediaItem.value, isNull);
    expect(files.deleted, ['a']);
  });

  test('si se quita mientras descarga, no queda el archivo', () async {
    await queue.playNow(video('a'));
    await queue.remove('a');
    files.deleted.clear();

    // La descarga llegó a terminar antes de enterarse.
    engine.complete(1);
    await settle();

    expect(files.deleted, ['a']);
    expect(audio.played, isEmpty);
    expect(ids(), isEmpty);
  });

  test('vaciar para, cancela y borra todo', () async {
    await queue.playNow(video('a'));

    await queue.clear();

    expect(ids(), isEmpty);
    expect(engine.cancelled, [1]);
    expect(files.kept.last, isEmpty);
    expect(repository.items, isEmpty);
  });

  test('cancelar la espera no suena, pero se sigue descargando', () async {
    await queue.playNow(video('a'));

    queue.cancelPending();
    engine.complete(1);
    await settle();

    expect(audio.played, isEmpty);
    expect(repository.items.single.audio, isNotNull);
  });

  test('mover cambia el orden y lo guarda', () async {
    for (final id in ['a', 'b', 'c']) {
      await queue.add(video(id));
    }

    await queue.move(2, 0);

    expect(ids(), ['c', 'a', 'b']);
    expect(repository.items.map((i) => i.id), ['c', 'a', 'b']);
  });

  test('sin formato de audio se recuerda y se avisa', () async {
    final failures = <Failure>[];
    queue.failures.listen(failures.add);
    await queue.playNow(video('a'));

    engine.fail(1, FailureCode.noAudio);
    await settle();

    expect(queue.state.noAudio, {'a'});
    expect(repository.withoutAudio, {'a'});
    expect(queue.state.items.single.failure!.code, FailureCode.noAudio);
    expect(queue.state.pendingId, isNull);
    expect(failures.single.code, FailureCode.noAudio);

    // Se puede reintentar; si sale bien, se quita el aviso.
    await queue.playItem('a');
    expect(queue.state.items.single.failure, isNull);
    engine.complete(2);
    await settle();
    expect(queue.state.noAudio, isEmpty);
  });

  test('al arrancar olvida los audios que ya no están', () async {
    repository.items = [
      QueueItem(video('a'), audio: audioFile('a')),
      QueueItem(video('b'), audio: audioFile('b')),
    ];
    files.missing.add('/audio/a.m4a');

    await queue.restore();

    expect(queue.state.items.first.audio, isNull);
    expect(queue.state.items.last.audio, isNotNull);
  });

  List<String> requested() => [for (final (id, _, _) in engine.enqueued) id];

  Future<void> addAll(List<String> list) async {
    for (final id in list) {
      await queue.add(video(id));
    }
  }

  test('encolar descarga en segundo plano: uno y luego otro', () async {
    await addAll(['a', 'b', 'c']);
    // El segundo espera a que termine el primero.
    expect(requested(), ['a']);

    engine.complete(1);
    await settle();
    expect(requested(), ['a', 'b']);

    engine.complete(2);
    await settle();
    // Con el primero y el segundo listos no se sigue.
    expect(requested(), ['a', 'b']);
    expect(audio.played, isEmpty);
  });

  test('al terminar uno suena el siguiente y se baja el de después', () async {
    await addAll(['a', 'b', 'c']);
    engine.complete(1);
    await settle();
    engine.complete(2);
    await settle();
    await queue.playItem('a');

    audio.finish();
    await settle();

    expect(audio.played, ['a', 'b']);
    expect(audio.isPlaying, isTrue);
    expect(requested(), ['a', 'b', 'c']);
  });

  test('si el siguiente no está listo, espera y suena al llegar', () async {
    await addAll(['a', 'b']);
    engine.complete(1);
    await settle();
    await queue.playItem('a');

    audio.finish();
    await settle();
    expect(audio.isPlaying, isFalse);
    expect(queue.state.pendingId, 'b');

    engine.complete(2);
    await settle();
    expect(audio.played, ['a', 'b']);
    expect(queue.state.pendingId, isNull);
  });

  test('en el paso automático, el que falla se marca y se salta', () async {
    await addAll(['a', 'b', 'c']);
    engine.complete(1);
    await settle();
    await queue.playItem('a');
    audio.finish();
    await settle();

    engine.fail(2, FailureCode.noAudio);
    await settle();

    expect(queue.state.noAudio, {'b'});
    expect(queue.state.pendingId, 'c');
    engine.complete(3);
    await settle();
    expect(audio.played, ['a', 'c']);
  });

  test('un fallo en segundo plano no avisa y pasa al siguiente', () async {
    final failures = <Failure>[];
    queue.failures.listen(failures.add);
    await addAll(['a', 'b', 'c']);

    engine.fail(1, FailureCode.engine);
    await settle();

    expect(failures, isEmpty);
    expect(queue.state.items.first.failure, isNotNull);
    expect(requested(), ['a', 'b']);
  });

  test('al terminar el último se para', () async {
    repository.items = [QueueItem(video('a'), audio: audioFile('a'))];
    await queue.playItem('a');

    audio.finish();
    await settle();

    expect(audio.isPlaying, isFalse);
    expect(queue.state.pendingId, isNull);
  });

  test('al arrancar descarga lo que falta y reintenta los fallos', () async {
    repository.items = [
      QueueItem(video('a'), failure: const Failure(FailureCode.engine)),
      QueueItem(video('b')),
    ];

    await queue.restore();

    expect(requested(), ['a']);
  });

  test('toma la duración del archivo si la lista no la traía', () async {
    await queue.add(video('corto', duration: Duration.zero, partial: true));
    await queue.add(video('largo'));

    engine.complete(1);
    await settle();
    engine.complete(2);
    await settle();

    expect(repository.items.first.video.duration, const Duration(minutes: 1));
    // La que ya se sabía no se toca.
    expect(
      repository.items.last.video.duration,
      const Duration(minutes: 62, seconds: 3),
    );
  });

  /// Tres vídeos con los dos primeros descargados.
  void twoDownloaded() => repository.items = [
    QueueItem(video('a'), audio: audioFile('a')),
    QueueItem(video('b'), audio: audioFile('b')),
    QueueItem(video('c')),
  ];

  for (final (name, playing) in [
    ('sin sonar nada', null),
    ('sonando el 1', 'a'),
  ]) {
    test('subir el tercero a la posición 2 lo descarga, $name', () async {
      twoDownloaded();
      await queue.restore();
      if (playing != null) await queue.playItem(playing);
      expect(requested(), isEmpty);

      await queue.move(2, 1);

      expect(ids(), ['a', 'c', 'b']);
      expect(requested(), ['c']);
      // El que baja a la posición 3 conserva su archivo.
      expect(repository.items.last.audio, isNotNull);
      expect(files.deleted, isEmpty);
    });
  }

  test('sonando el 2, lo que queda por encima de él no se descarga', () async {
    twoDownloaded();
    await queue.playItem('b');
    // Con «b» sonando, «c» es el siguiente y ya se está bajando.
    expect(requested(), ['c']);

    await queue.move(2, 0);

    expect(ids(), ['c', 'a', 'b']);
    expect(engine.cancelled, [1]);
  });

  test('«Reproducir» una lista sustituye la cola y suena el primero', () async {
    await addAll(['x']);

    await queue.playAll([video('a'), video('b'), video('a')]);
    expect(ids(), ['a', 'b']);
    expect(queue.state.pendingId, 'a');

    engine.complete(engine.enqueued.length);
    await settle();

    expect(audio.played, ['a']);
    expect(requested().last, 'b');
  });

  test('añadir una lista dice cuántos entran', () async {
    await addAll(['a']);

    final added = await queue.addAll([video('a'), video('b'), video('c')]);

    expect(added, 2);
    expect(ids(), ['a', 'b', 'c']);
  });
}
