import 'dart:async';

import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/contracts/audio_files.dart';
import 'package:podvidious/app/application/contracts/audio_playback.dart';
import 'package:podvidious/app/application/contracts/download_engine.dart';
import 'package:podvidious/app/application/contracts/queue_repository.dart';
import 'package:podvidious/app/application/models/audio_quality.dart';
import 'package:podvidious/app/application/models/audio_variant.dart';
import 'package:podvidious/app/application/models/download_task.dart';
import 'package:podvidious/app/application/models/queue_item.dart';
import 'package:podvidious/app/application/models/queue_state.dart';
import 'package:podvidious/app/application/models/video.dart';

/// La cola: qué hay, qué se descarga y qué suena. No depende de ninguna
/// pantalla. Solo se guardan audios de lo que está en ella.
///
/// Descarga de uno en uno y sin que haga falta reproducir: siempre el vídeo
/// actual (el cargado o, si no hay, el primero) y los [_ahead] siguientes. Al
/// terminar uno pasa solo al siguiente.
class PlayQueue {
  PlayQueue({
    required this.repository,
    required this.engine,
    required this.files,
    required this.playback,
    required this.preferences,
  });

  final QueueRepository repository;
  final DownloadEngine engine;
  final AudioFiles files;
  final AudioPlayback playback;

  /// La calidad y el volumen elegidos en Configuración.
  final (AudioQuality, AudioVariant) Function() preferences;

  final _changes = StreamController<QueueState>.broadcast();
  final _failures = StreamController<Failure>.broadcast();

  /// Qué vídeo descarga cada tarea del motor.
  final _tasks = <int, String>{};

  /// Cuántos vídeos se tienen listos por delante del actual.
  static const _ahead = 1;

  QueueState _state = const QueueState();
  Future<void>? _restored;
  StreamSubscription<DownloadTask>? _subscription;
  StreamSubscription<String>? _completions;

  /// Si se está esperando por el paso automático, y no porque se pidiera.
  bool _advancing = false;

  QueueState get state => _state;
  Stream<QueueState> get changes => _changes.stream;

  /// Fallos de las descargas, para avisar al usuario.
  Stream<Failure> get failures => _failures.stream;

  /// Carga la cola guardada. Solo lo hace la primera vez.
  Future<void> restore() => _restored ??= _restore();

  Future<void> _restore() async {
    final items = <QueueItem>[];
    for (final item in await repository.load()) {
      // El archivo puede haber desaparecido.
      final lost = item.audio != null && !await files.exists(item.audio!.path);
      // Un fallo pasajero (sin red, por ejemplo) se vuelve a intentar.
      final transient = item.failure?.code == FailureCode.engine;
      items.add(
        lost
            ? QueueItem(item.video)
            : transient
            ? QueueItem(item.video, audio: item.audio)
            : item,
      );
    }
    _emit(_state.copyWith(items: items, noAudio: await repository.noAudio()));
    _subscription = engine.tasks.listen(_onTask);
    _completions = playback.completed.listen(_onCompleted);
    // Sin esperar: la interfaz no depende de que el motor responda.
    unawaited(_schedule());
  }

  /// «Reproducir»: la cola pasa a ser solo este vídeo.
  Future<void> playNow(Video video) => playAll([video]);

  /// La cola pasa a ser [videos], y suena el primero.
  Future<void> playAll(List<Video> videos) async {
    await restore();
    final seen = <String>{};
    final items = [
      for (final video in videos)
        if (seen.add(video.id))
          // Lo ya descargado se aprovecha.
          QueueItem(video, audio: _item(video.id)?.audio),
    ];
    if (items.isEmpty) return;
    final first = items.first;
    _advancing = false;

    for (final id in _state.downloading.keys.toList()) {
      if (id != first.id) _cancel(id);
    }
    if (playback.currentId != first.id) await playback.stop();
    _emit(
      _state.copyWith(
        items: items,
        pendingId: first.audio == null ? first.id : null,
      ),
    );
    await repository.save(_state.items);
    await files.deleteAllExcept(seen);

    if (first.audio != null) await playback.play(first);
    await _schedule();
  }

  /// «Añadir a la cola»: al final. `false` si ya estaba.
  Future<bool> add(Video video) async => await addAll([video]) > 0;

  /// Añade al final los que no estén. Devuelve cuántos.
  Future<int> addAll(List<Video> videos) async {
    await restore();
    final seen = {for (final item in _state.items) item.id};
    final added = [
      for (final video in videos)
        if (seen.add(video.id)) QueueItem(video),
    ];
    if (added.isEmpty) return 0;

    _emit(_state.copyWith(items: [..._state.items, ...added]));
    await repository.save(_state.items);
    await _schedule();
    return added.length;
  }

  /// Salta a un elemento de la cola sin vaciarla.
  Future<void> playItem(String videoId) async {
    await restore();
    if (_item(videoId) == null) return;
    _advancing = false;
    await _playOrWait(videoId);
  }

  /// Deja de esperar para escucharlo. La descarga sigue si le corresponde.
  void cancelPending() {
    _advancing = false;
    _emit(_state.copyWith(pendingId: null));
  }

  Future<void> remove(String videoId) async {
    await restore();
    _cancel(videoId);
    if (playback.currentId == videoId) await playback.stop();
    _emit(
      _state.copyWith(
        items: [
          for (final item in _state.items)
            if (item.id != videoId) item,
        ],
        pendingId: _state.pendingId == videoId ? null : _state.pendingId,
      ),
    );
    await repository.save(_state.items);
    await files.delete(videoId);
    await _schedule();
  }

  /// Mueve el elemento de la posición [from] a la posición [to].
  Future<void> move(int from, int to) async {
    await restore();
    final items = [..._state.items];
    items.insert(to, items.removeAt(from));
    _emit(_state.copyWith(items: items));
    await repository.save(items);
    await _schedule();
  }

  /// Vacía la cola y borra los audios descargados.
  Future<void> clear() async {
    await restore();
    for (final id in _state.downloading.keys.toList()) {
      _cancel(id);
    }
    await playback.stop();
    _emit(_state.copyWith(items: [], pendingId: null));
    await repository.save(const []);
    await files.deleteAllExcept(const {});
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    await _completions?.cancel();
    await _changes.close();
    await _failures.close();
  }

  /// Lo reproduce si está descargado; si no, lo pide y suena al llegar.
  Future<void> _playOrWait(String videoId) async {
    final item = _item(videoId)!;

    if (item.audio != null) {
      _emit(_state.copyWith(pendingId: null));
      await playback.play(item);
    } else {
      // Se olvida el fallo anterior para reintentarlo.
      _replace(videoId, (item) => QueueItem(item.video));
      _emit(_state.copyWith(pendingId: videoId));
    }
    await _schedule();
  }

  Future<void> _onCompleted(String videoId) async {
    // Si ya se espera otro, ese es el que toca.
    if (_state.pendingId != null) return;
    await _advanceFrom(videoId);
  }

  /// Pasa al siguiente que no haya fallado; si no queda ninguno, se para.
  Future<void> _advanceFrom(String videoId) async {
    final index = _state.items.indexWhere((item) => item.id == videoId);
    if (index < 0) return;
    final next = _state.items
        .skip(index + 1)
        .where((item) => item.failure == null)
        .firstOrNull;

    if (next == null) {
      _advancing = false;
      await playback.pause();
      return;
    }
    _advancing = next.audio == null;
    // Mientras se descarga, en pausa.
    if (next.audio == null) await playback.pause();
    await _playOrWait(next.id);
  }

  /// Los que deben estar descargados, en el orden en que se piden.
  List<QueueItem> _window() {
    final current = _state.items.indexWhere(
      (item) => item.id == playback.currentId,
    );
    final from = current < 0 ? 0 : current;

    return [
      for (final (index, item) in _state.items.indexed)
        // El actual cuenta aunque esté marcado; los que fallaron se saltan.
        if (index >= from && (item.failure == null || index == current)) item,
    ].take(1 + _ahead).toList();
  }

  /// Ajusta la descarga en marcha a lo que hace falta ahora.
  Future<void> _schedule() async {
    final pending = _state.pendingId;
    final window = _window();
    final wanted = [
      ?pending,
      for (final item in window)
        if (item.audio == null && item.failure == null) item.id,
    ];
    final target = wanted.firstOrNull;
    final running = _state.downloading.keys.firstOrNull;

    if (running != null) {
      if (running == target) return;
      // Lo que se está esperando tiene preferencia; lo demás que aún haga
      // falta se deja terminar.
      final urgent = pending != null && running != pending;
      if (!urgent && wanted.contains(running)) return;
      _cancel(running);
    }
    if (target != null) await _download(target);
  }

  Future<void> _download(String videoId) async {
    if (_state.downloading.containsKey(videoId)) return;
    _emit(_state.copyWith(downloading: {..._state.downloading, videoId: null}));

    final (quality, variant) = preferences();
    final result = await engine.enqueue(
      'https://www.youtube.com/watch?v=$videoId',
      quality,
      variant,
    );
    switch (result) {
      case Left(value: final failure):
        _fail(videoId, failure);
      case Right(value: final taskId):
        // Puede haberse cancelado mientras se encolaba.
        if (_state.downloading.containsKey(videoId)) {
          _tasks[taskId] = videoId;
        } else {
          await engine.cancel(taskId);
        }
    }
  }

  void _cancel(String videoId) {
    for (final MapEntry(key: taskId, value: id) in _tasks.entries.toList()) {
      if (id != videoId) continue;
      _tasks.remove(taskId);
      engine.cancel(taskId);
    }
    _emit(
      _state.copyWith(downloading: {..._state.downloading}..remove(videoId)),
    );
  }

  void _onTask(DownloadTask task) {
    final videoId = _tasks[task.id];

    switch (task.status) {
      case DownloadStatus.done:
        _tasks.remove(task.id);
        _finish(task);
      case DownloadStatus.error:
        _tasks.remove(task.id);
        if (videoId != null) _fail(videoId, task.failure!);
      case DownloadStatus.queued || DownloadStatus.downloading:
        if (videoId == null) return;
        _emit(
          _state.copyWith(
            downloading: {..._state.downloading, videoId: task.progress},
          ),
        );
    }
  }

  Future<void> _finish(DownloadTask task) async {
    final episode = task.episode!;
    final id = episode.id;

    if (_item(id) == null) {
      // Se quitó mientras se descargaba: no debe quedar el archivo.
      if (!_state.downloading.containsKey(id)) await files.delete(id);
      return;
    }

    _replace(
      id,
      (item) => QueueItem(
        // Las listas no siempre traen la duración; el archivo sí.
        item.video.duration > Duration.zero
            ? item.video
            : item.video.withDuration(episode.duration),
        audio: AudioFile(
          path: episode.path,
          ext: episode.ext,
          codec: episode.codec,
          bitrate: episode.bitrate,
          size: episode.size,
        ),
      ),
    );
    final wanted = _state.pendingId == id;
    final hadNoAudio = _state.noAudio.contains(id);
    _emit(
      _state.copyWith(
        downloading: {..._state.downloading}..remove(id),
        pendingId: wanted ? null : _state.pendingId,
        noAudio: {..._state.noAudio}..remove(id),
      ),
    );
    await repository.save(_state.items);
    if (hadNoAudio) await repository.saveNoAudio(_state.noAudio);
    final item = _item(id);
    if (wanted && item != null) {
      _advancing = false;
      await playback.play(item);
    }
    await _schedule();
  }

  Future<void> _fail(String videoId, Failure failure) async {
    if (!_state.downloading.containsKey(videoId)) return;
    final noAudio = failure.code == FailureCode.noAudio;
    final waited = _state.pendingId == videoId;

    _replace(
      videoId,
      (item) => QueueItem(item.video, audio: item.audio, failure: failure),
    );
    _emit(
      _state.copyWith(
        downloading: {..._state.downloading}..remove(videoId),
        pendingId: waited ? null : _state.pendingId,
        noAudio: noAudio ? {..._state.noAudio, videoId} : _state.noAudio,
      ),
    );
    // Lo que baja por delante solo se marca; se avisa de lo que se esperaba.
    if (waited) _failures.add(failure);
    await repository.save(_state.items);
    if (noAudio) await repository.saveNoAudio(_state.noAudio);

    // En el paso automático, el que falla se salta.
    if (waited && _advancing) {
      await _advanceFrom(videoId);
    } else {
      await _schedule();
    }
  }

  QueueItem? _item(String videoId) =>
      _state.items.where((item) => item.id == videoId).firstOrNull;

  void _replace(String videoId, QueueItem Function(QueueItem item) change) {
    _emit(
      _state.copyWith(
        items: [
          for (final item in _state.items)
            item.id == videoId ? change(item) : item,
        ],
      ),
    );
  }

  void _emit(QueueState state) {
    _state = state;
    if (!_changes.isClosed) _changes.add(state);
  }
}
