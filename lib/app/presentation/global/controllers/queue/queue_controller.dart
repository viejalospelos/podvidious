import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/queue_state.dart';
import 'package:podvidious/app/application/models/video.dart';
import 'package:podvidious/app/application/services/play_queue.dart';
import 'package:podvidious/app/infrastructure/services/audio/audio_playback_impl.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';

/// La cola es del proceso, no de la interfaz.
final playQueueProvider = Provider<PlayQueue>((ref) {
  final queue = PlayQueue(
    repository: ref.watch(queueRepositoryProvider),
    engine: ref.watch(downloadEngineProvider),
    files: ref.watch(audioFilesProvider),
    playback: AudioPlaybackImpl(ref.watch(audioHandlerProvider)),
    preferences: () {
      final settings = ref.read(settingsControllerProvider);
      return (settings.quality, settings.variant);
    },
  );
  ref.onDispose(queue.dispose);
  return queue;
});

final queueControllerProvider = NotifierProvider<QueueController, QueueState>(
  QueueController.new,
);

final queueFailuresProvider = StreamProvider<Failure>(
  (ref) => ref.watch(playQueueProvider).failures,
);

/// Refleja la cola en la interfaz y le pasa lo que pide el usuario.
class QueueController extends Notifier<QueueState> {
  PlayQueue get _queue => ref.read(playQueueProvider);

  @override
  QueueState build() {
    final queue = ref.watch(playQueueProvider);
    final changes = queue.changes.listen((value) => state = value);
    ref.onDispose(changes.cancel);
    queue.restore().then((_) {
      if (ref.mounted) state = queue.state;
    });
    return queue.state;
  }

  Future<void> playNow(Video video) => _queue.playNow(video);
  Future<void> playAll(List<Video> videos) => _queue.playAll(videos);
  Future<bool> add(Video video) => _queue.add(video);
  Future<int> addAll(List<Video> videos) => _queue.addAll(videos);
  Future<void> playItem(String videoId) => _queue.playItem(videoId);
  Future<void> remove(String videoId) => _queue.remove(videoId);
  Future<void> move(int from, int to) => _queue.move(from, to);
  Future<void> clear() => _queue.clear();
  void cancelPending() => _queue.cancelPending();
}
