import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/presentation/global/controllers/session/session_controller.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podvidious/app/presentation/modules/playlists/controller/state/playlists_state.dart';

final playlistsControllerProvider =
    NotifierProvider<PlaylistsController, PlaylistsState>(
      PlaylistsController.new,
    );

class PlaylistsController extends Notifier<PlaylistsState> {
  /// Para descartar respuestas de una sesión o instancia anterior.
  int _request = 0;

  @override
  PlaylistsState build() {
    // Al cambiar de cuenta o de instancia se vuelve a pedir.
    ref.watch(sessionControllerProvider.select((s) => s.session?.token));
    ref.watch(settingsControllerProvider.select((s) => s.instanceUrl));
    Future.microtask(load);
    return const PlaylistsState();
  }

  Future<void> load() async {
    final url = ref.read(settingsControllerProvider).instanceUrl;
    final session = ref.read(sessionControllerProvider).session;
    final request = ++_request;
    if (url == null || session == null) return;

    state = state.copyWith(loading: true, failure: null);
    final result = await ref
        .read(playlistRepositoryProvider)
        .playlists(url, session);
    if (!ref.mounted || request != _request) return;

    state = switch (result) {
      Left(value: final failure) => state.copyWith(
        loading: false,
        failure: failure,
      ),
      Right(value: final playlists) => state.copyWith(
        loading: false,
        playlists: playlists,
      ),
    };
  }
}
