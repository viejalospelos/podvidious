import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Une `just_audio` con la notificación, los auriculares y el segundo plano.
class PodtubeAudioHandler extends BaseAudioHandler with SeekHandler {
  PodtubeAudioHandler() {
    _player.playbackEventStream.listen(
      (_) => _publishState(),
      onError: (Object e, StackTrace _) =>
          debugPrint('Error del reproductor: $e'),
    );
    _player.playingStream.listen((_) => _publishState());
  }

  final _player = AudioPlayer();

  /// El archivo local va en `extras['path']`.
  @override
  Future<void> playMediaItem(MediaItem mediaItem) async {
    this.mediaItem.add(mediaItem);
    await _player.setFilePath(mediaItem.extras!['path'] as String);
    await play();
  }

  @override
  Future<void> play() async {
    if (_player.processingState == ProcessingState.completed) {
      await _player.seek(Duration.zero);
    }
    // `play` no termina hasta que se pausa: no se espera.
    _player.play();
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }

  void _publishState() {
    final completed = _player.processingState == ProcessingState.completed;
    final playing = _player.playing && !completed;

    playbackState.add(
      PlaybackState(
        controls: [
          playing ? MediaControl.pause : MediaControl.play,
          MediaControl.stop,
        ],
        systemActions: const {MediaAction.seek},
        androidCompactActionIndices: const [0],
        processingState: switch (_player.processingState) {
          ProcessingState.idle => AudioProcessingState.idle,
          ProcessingState.loading => AudioProcessingState.loading,
          ProcessingState.buffering => AudioProcessingState.buffering,
          ProcessingState.ready => AudioProcessingState.ready,
          ProcessingState.completed => AudioProcessingState.completed,
        },
        playing: playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
      ),
    );
  }
}
