import 'package:audio_service/audio_service.dart';
import 'package:podvidious/app/application/contracts/audio_playback.dart';
import 'package:podvidious/app/application/models/queue_item.dart';

/// Reproducción a través de `audio_service`.
class AudioPlaybackImpl implements AudioPlayback {
  AudioPlaybackImpl(this._handler);

  final AudioHandler _handler;

  @override
  String? get currentId => _handler.mediaItem.value?.id;

  @override
  Stream<String> get completed => _handler.playbackState
      .map((state) => state.processingState == AudioProcessingState.completed)
      // Solo el momento en que termina.
      .distinct()
      .where((done) => done && currentId != null)
      .map((_) => currentId!);

  @override
  Future<void> pause() => _handler.pause();

  @override
  Future<void> play(QueueItem item) {
    if (currentId == item.id) return _handler.play();

    final video = item.video;
    final thumbnail = video.thumbnail;
    return _handler.playMediaItem(
      MediaItem(
        id: video.id,
        title: video.title,
        artist: video.author,
        duration: video.duration > Duration.zero ? video.duration : null,
        artUri: thumbnail == null ? null : Uri.parse(thumbnail),
        extras: {'path': item.audio!.path},
      ),
    );
  }

  @override
  Future<void> stop() => _handler.stop();
}
