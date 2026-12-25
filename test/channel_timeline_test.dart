import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/application/models/video_page.dart';
import 'package:podvidious/app/application/services/channel_timeline.dart';

import 'fakes.dart';

DateTime day(int n) => DateTime(2026, 1, n);

VideoPage page(Map<String, int> videos, {bool more = false}) => VideoPage([
  for (final MapEntry(:key, :value) in videos.entries)
    video(key, published: day(value)),
], continuation: more ? 'sigue' : null);

List<String> ids(ChannelTimeline timeline) => [
  for (final video in timeline.videos) video.id,
];

void main() {
  test('mezcla vídeos y directos por fecha', () {
    final timeline = const ChannelTimeline()
        .add(ChannelSource.videos, page({'v20': 20, 'v10': 10}))
        .add(ChannelSource.streams, page({'s15': 15, 's5': 5}));

    expect(ids(timeline), ['v20', 's15', 'v10', 's5']);
    expect(timeline.next, isNull);
  });

  test('no enseña lo que la siguiente tanda podría desordenar', () {
    // A los vídeos les queda por cargar lo anterior al día 18.
    var timeline = const ChannelTimeline()
        .add(ChannelSource.videos, page({'v20': 20, 'v18': 18}, more: true))
        .add(ChannelSource.streams, page({'s19': 19, 's2': 2}, more: true));

    expect(ids(timeline), ['v20', 's19', 'v18']);
    expect(timeline.next, ChannelSource.videos);

    timeline = timeline.add(ChannelSource.videos, page({'v3': 3}, more: true));
    expect(ids(timeline), ['v20', 's19', 'v18', 'v3']);
    // Los vídeos (día 3) siguen menos atrás que los directos (día 2).
    expect(timeline.next, ChannelSource.videos);

    timeline = timeline.add(ChannelSource.videos, page({'v1': 1}));
    expect(ids(timeline), ['v20', 's19', 'v18', 'v3', 's2']);
    expect(timeline.next, ChannelSource.streams);
  });

  test('una tanda sin nada nuevo deja de pedirse', () {
    final timeline = const ChannelTimeline()
        .add(ChannelSource.videos, page({'a': 2}, more: true))
        .add(ChannelSource.videos, page({'a': 2}, more: true));

    expect(ids(timeline), ['a']);
    expect(timeline.next, isNull);
  });
}
