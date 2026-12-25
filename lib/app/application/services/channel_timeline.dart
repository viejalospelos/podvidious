import 'package:podvidious/app/application/models/video.dart';
import 'package:podvidious/app/application/models/video_page.dart';

/// YouTube separa los vídeos de un canal de sus directos grabados.
enum ChannelSource { videos, streams }

/// Mezcla las dos listas de un canal, cada una paginada por su lado, en una sola
/// ordenada por fecha.
class ChannelTimeline {
  const ChannelTimeline([this._sources = const {}]);

  final Map<ChannelSource, VideoPage> _sources;

  bool has(ChannelSource source) => _sources.containsKey(source);

  String? continuation(ChannelSource source) => _sources[source]?.continuation;

  /// Añade una tanda de [source].
  ChannelTimeline add(ChannelSource source, VideoPage page) {
    final known = {
      for (final loaded in _sources.values)
        for (final video in loaded.videos) video.id,
    };
    final added = page.videos.where((video) => known.add(video.id)).toList();

    return ChannelTimeline({
      ..._sources,
      source: VideoPage(
        [...?_sources[source]?.videos, ...added],
        // Sin nada nuevo no se sigue pidiendo.
        continuation: added.isEmpty ? null : page.continuation,
      ),
    });
  }

  /// La lista que quedó más atrás en el tiempo marca hasta dónde se puede
  /// enseñar: más allá, la siguiente tanda podría colar vídeos por en medio.
  ({ChannelSource? source, DateTime? date}) get _limit {
    ChannelSource? source;
    DateTime? date;

    for (final MapEntry(:key, :value) in _sources.entries) {
      if (value.continuation == null) continue;
      final oldest = value.videos.lastOrNull?.published;
      if (source == null ||
          (oldest != null && date != null && oldest.isAfter(date))) {
        source = key;
        date = oldest;
      }
    }
    return (source: source, date: date);
  }

  /// La lista de la que pedir la siguiente tanda, o `null` si no queda nada.
  ChannelSource? get next => _limit.source;

  /// Del más reciente al más antiguo.
  List<Video> get videos {
    final limit = _limit.date;
    final all = [
      for (final source in ChannelSource.values) ...?_sources[source]?.videos,
    ];
    final visible = limit == null
        ? all
        : all.where((v) => !(v.published?.isBefore(limit) ?? false)).toList();

    DateTime date(Video video) => video.published ?? DateTime(0);
    return visible..sort((a, b) => date(b).compareTo(date(a)));
  }
}
