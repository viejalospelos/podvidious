import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/presentation/global/controllers/session/session_controller.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podvidious/app/presentation/modules/playlists/controller/state/playlist_videos_state.dart';
import 'package:podvidious/app/application/models/video.dart';

final playlistVideosControllerProvider = NotifierProvider.autoDispose
    .family<PlaylistVideosController, PlaylistVideosState, String>(
      PlaylistVideosController.new,
    );

class PlaylistVideosController extends Notifier<PlaylistVideosState> {
  PlaylistVideosController(this.playlistId);

  final String playlistId;
  int _request = 0;

  @override
  PlaylistVideosState build() {
    ref.watch(sessionControllerProvider.select((s) => s.session?.token));
    ref.watch(settingsControllerProvider.select((s) => s.instanceUrl));
    Future.microtask(load);
    return const PlaylistVideosState();
  }

  /// Carga o actualiza desde el principio.
  Future<void> load() => _load(1);

  Future<void> loadMore() async {
    if (state.loading || !state.hasMore || state.failure != null) return;
    await _load(state.page + 1);
  }

  /// Carga las páginas que falten y devuelve los vídeos que se pueden
  /// escuchar. `null` si alguna página falla.
  Future<List<Video>?> loadAll() async {
    while (state.hasMore && state.failure == null) {
      final page = state.page;
      await _load(page + 1);
      if (!ref.mounted || state.page == page) break;
    }
    if (!ref.mounted || state.failure != null) return null;
    return [
      for (final video in state.videos)
        if (!video.unavailable) video,
    ];
  }

  /// Repite lo que falló: la primera página o la siguiente.
  Future<void> retry() => _load(state.videos.isEmpty ? 1 : state.page + 1);

  Future<void> _load(int page) async {
    final url = ref.read(settingsControllerProvider).instanceUrl;
    final session = ref.read(sessionControllerProvider).session;
    final request = ++_request;
    if (url == null || session == null) return;

    state = state.copyWith(loading: true, failure: null);
    final result = await ref
        .read(playlistRepositoryProvider)
        .videos(url, session, playlistId, page: page);
    if (!ref.mounted || request != _request) return;

    switch (result) {
      case Left(value: final failure):
        state = state.copyWith(loading: false, failure: failure);
      case Right(value: final videos):
        final previous = page == 1 ? const <Never>[] : state.videos;
        final known = {for (final video in previous) video.id};
        final added = videos.where((video) => known.add(video.id)).toList();
        state = state.copyWith(
          loading: false,
          page: page,
          videos: [...previous, ...added],
          hasMore: added.isNotEmpty,
        );
    }
  }
}
