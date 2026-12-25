import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/presentation/global/controllers/session/session_controller.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podvidious/app/presentation/modules/feed/controller/state/feed_state.dart';

final feedControllerProvider = NotifierProvider<FeedController, FeedState>(
  FeedController.new,
);

class FeedController extends Notifier<FeedState> {
  /// Para descartar respuestas de una petición anterior.
  int _request = 0;

  @override
  FeedState build() {
    // Al cambiar de cuenta o de instancia se vuelve a pedir.
    ref.watch(sessionControllerProvider.select((s) => s.session?.token));
    ref.watch(settingsControllerProvider.select((s) => s.instanceUrl));
    Future.microtask(load);
    return const FeedState();
  }

  /// Carga o actualiza desde el principio; lo que ya se ve se mantiene.
  Future<void> load() => _load(1);

  Future<void> loadMore() async {
    if (state.loading || !state.hasMore || state.failure != null) return;
    await _load(state.page + 1);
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
        .read(videoRepositoryProvider)
        .feed(url, session, page: page);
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
          // Según las preferencias de la cuenta puede no haber páginas.
          hasMore: added.isNotEmpty,
        );
    }
  }
}
