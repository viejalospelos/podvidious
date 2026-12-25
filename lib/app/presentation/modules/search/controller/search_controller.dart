import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podvidious/app/presentation/modules/search/controller/state/search_state.dart';

final videoSearchControllerProvider =
    NotifierProvider.autoDispose<VideoSearchController, SearchState>(
      VideoSearchController.new,
    );

/// `SearchController` ya es de Flutter: de ahí el nombre.
class VideoSearchController extends Notifier<SearchState> {
  /// Para descartar respuestas de una búsqueda anterior.
  int _request = 0;

  @override
  SearchState build() => const SearchState();

  Future<void> search(String text) async {
    final query = text.trim();
    if (query.isEmpty) return;

    state = SearchState(query: query);
    await _load(1);
  }

  Future<void> loadMore() async {
    if (state.loading || !state.hasMore || state.failure != null) return;
    await _load(state.page + 1);
  }

  /// Repite la página que falló.
  Future<void> retry() => _load(state.page + 1);

  Future<void> _load(int page) async {
    final url = ref.read(settingsControllerProvider).instanceUrl;
    if (url == null || state.query.isEmpty) return;

    final request = ++_request;
    state = state.copyWith(loading: true, failure: null);
    final result = await ref
        .read(videoRepositoryProvider)
        .search(url, state.query, page: page);
    if (!ref.mounted || request != _request) return;

    switch (result) {
      case Left(value: final failure):
        state = state.copyWith(loading: false, failure: failure);
      case Right(value: final videos):
        // Las páginas pueden repetir vídeos.
        final known = {for (final video in state.videos) video.id};
        final added = videos.where((video) => known.add(video.id)).toList();
        state = state.copyWith(
          loading: false,
          page: page,
          videos: [...state.videos, ...added],
          hasMore: added.isNotEmpty,
        );
    }
  }
}
