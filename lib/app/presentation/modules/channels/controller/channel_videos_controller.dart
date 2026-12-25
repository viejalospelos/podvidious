import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/services/channel_timeline.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podvidious/app/presentation/modules/channels/controller/state/channel_videos_state.dart';

final channelVideosControllerProvider = NotifierProvider.autoDispose
    .family<ChannelVideosController, ChannelVideosState, String>(
      ChannelVideosController.new,
    );

class ChannelVideosController extends Notifier<ChannelVideosState> {
  ChannelVideosController(this.channelId);

  final String channelId;
  int _request = 0;

  @override
  ChannelVideosState build() {
    ref.watch(settingsControllerProvider.select((s) => s.instanceUrl));
    Future.microtask(load);
    return const ChannelVideosState();
  }

  /// Carga o actualiza desde el principio: vídeos y directos a la vez.
  Future<void> load() => _fetch({
    for (final source in ChannelSource.values) source: null,
  }, restart: true);

  Future<void> loadMore() async {
    final source = state.timeline.next;
    if (state.loading || source == null || state.failure != null) return;
    await _fetch({source: state.timeline.continuation(source)});
  }

  /// Repite lo que falló: una primera tanda o la siguiente.
  Future<void> retry() async {
    final missing = ChannelSource.values.where((s) => !state.timeline.has(s));
    if (missing.isNotEmpty) {
      return _fetch({for (final source in missing) source: null});
    }
    final source = state.timeline.next;
    if (source != null) {
      await _fetch({source: state.timeline.continuation(source)});
    }
  }

  Future<void> _fetch(
    Map<ChannelSource, String?> wanted, {
    bool restart = false,
  }) async {
    final url = ref.read(settingsControllerProvider).instanceUrl;
    if (url == null) return;

    final request = ++_request;
    state = state.copyWith(loading: true, failure: null);
    final repository = ref.read(channelRepositoryProvider);
    final results = await Future.wait([
      for (final MapEntry(:key, :value) in wanted.entries)
        repository
            .videos(url, channelId, source: key, continuation: value)
            .then((result) => (source: key, result: result)),
    ]);
    if (!ref.mounted || request != _request) return;

    var timeline = restart ? const ChannelTimeline() : state.timeline;
    var loaded = false;
    Failure? failed;
    for (final (:source, :result) in results) {
      switch (result) {
        case Left(value: final failure):
          failed = failure;
        case Right(value: final page):
          timeline = timeline.add(source, page);
          loaded = true;
      }
    }

    state = state.copyWith(
      loading: false,
      failure: failed,
      // Si no llegó nada, se queda lo que había.
      timeline: loaded ? timeline : state.timeline,
    );
  }
}
