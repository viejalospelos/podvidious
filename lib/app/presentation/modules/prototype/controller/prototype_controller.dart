import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podtube/app/providers.dart';
import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/core/failure/failure.dart';
import 'package:podtube/app/application/models/audio_quality.dart';
import 'package:podtube/app/application/models/download_task.dart';
import 'package:podtube/app/application/models/episode.dart';
import 'package:podtube/app/presentation/modules/prototype/controller/state/prototype_state.dart';
import 'package:podtube/app/presentation/modules/prototype/text/texts.dart';

final prototypeControllerProvider =
    NotifierProvider<PrototypeController, PrototypeState>(
      PrototypeController.new,
    );

class PrototypeController extends Notifier<PrototypeState> {
  /// Tareas que hay que reproducir al terminar.
  final _playWhenDone = <int>{};

  @override
  PrototypeState build() {
    final subscription = ref
        .watch(downloadEngineProvider)
        .tasks
        .listen(_onTask);
    ref.onDispose(subscription.cancel);
    Future.microtask(() {
      reload();
      loadVersions();
    });
    return const PrototypeState();
  }

  void setQuality(AudioQuality quality) =>
      state = state.copyWith(quality: quality);

  Future<Either<Failure, int>> download(
    String url, {
    required bool playWhenDone,
  }) async {
    final text = url.trim();
    if (!text.startsWith('http')) {
      return Either.left(const Failure(invalidUrlMsg));
    }

    final result = await ref
        .read(downloadEngineProvider)
        .enqueue(text, state.quality);
    if (result case Right(value: final id) when playWhenDone) {
      _playWhenDone.add(id);
    }
    return result;
  }

  Future<void> play(Episode episode) {
    final thumbnail = episode.thumbnail;
    return ref
        .read(audioHandlerProvider)
        .playMediaItem(
          MediaItem(
            id: episode.id,
            title: episode.title,
            artist: episode.author,
            duration: episode.duration,
            artUri: thumbnail == null ? null : Uri.parse(thumbnail),
            extras: {'path': episode.path},
          ),
        );
  }

  Future<void> reload() async {
    final episodes = await ref.read(episodesRepositoryProvider).getAll();
    state = state.copyWith(episodes: episodes);
  }

  Future<void> loadVersions() async {
    switch (await ref.read(downloadEngineProvider).versions()) {
      case Left(value: final failure):
        state = state.copyWith(engineError: failure.message);
      case Right(value: final versions):
        state = state.copyWith(versions: versions, engineError: null);
    }
  }

  Future<String> update() async {
    state = state.copyWith(updating: true);
    final result = await ref.read(downloadEngineProvider).update();
    state = state.copyWith(updating: false);
    await loadVersions();

    return switch (result) {
      Left(value: final failure) => failure.message,
      Right(value: (updated: true, :final version)) => updatedMsg(version),
      Right() => upToDateMsg,
    };
  }

  Future<void> restart() => ref.read(downloadEngineProvider).restart();

  void _onTask(DownloadTask task) {
    state = state.copyWith(tasks: {...state.tasks, task.id: task});

    if (task.status == DownloadStatus.done) {
      reload();
      if (_playWhenDone.remove(task.id)) play(task.episode!);
    } else if (task.status == DownloadStatus.error) {
      _playWhenDone.remove(task.id);
    }
  }
}
