import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/app_settings.dart';
import 'package:podvidious/app/application/models/video.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podvidious/app/presentation/modules/popular/controller/popular_controller.dart';
import 'package:podvidious/app/presentation/modules/search/controller/search_controller.dart';

import 'fakes.dart';

ProviderContainer container(FakeVideoRepository videos) {
  final container = ProviderContainer.test(
    overrides: [
      videoRepositoryProvider.overrideWithValue(videos),
      initialSettingsProvider.overrideWithValue(
        const AppSettings(instanceUrl: 'http://casa:3000'),
      ),
      settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
    ],
  );
  // La búsqueda se descarta si nadie la escucha.
  container.listen(videoSearchControllerProvider, (_, _) {});
  return container;
}

/// Cada búsqueda espera a que el test la responda.
class DeferredVideoRepository extends FakeVideoRepository {
  final answers = <String, Completer<List<Video>>>{};

  @override
  Future<Either<Failure, List<Video>>> search(
    String instanceUrl,
    String query, {
    int page = 1,
  }) async {
    final answer = answers[query] = Completer<List<Video>>();
    return Either.right(await answer.future);
  }
}

List<String> ids(List<Video> videos) => [for (final video in videos) video.id];

void main() {
  test('una respuesta que llega tarde no pisa la búsqueda nueva', () async {
    final videos = DeferredVideoRepository();
    final providers = container(videos);
    final search = providers.read(videoSearchControllerProvider.notifier);

    final first = search.search('uno');
    final second = search.search('dos');
    videos.answers['dos']!.complete([video('nuevo')]);
    videos.answers['uno']!.complete([video('viejo')]);
    await Future.wait([first, second]);

    final state = providers.read(videoSearchControllerProvider);
    expect(state.query, 'dos');
    expect(ids(state.videos), ['nuevo']);
  });

  test('si falla otra página se conserva lo visto y se reintenta', () async {
    final videos = FakeVideoRepository(
      pages: [
        [video('a')],
        [video('b')],
      ],
    );
    final providers = container(videos);
    final search = providers.read(videoSearchControllerProvider.notifier);
    await search.search('algo');

    videos.error = FailureCode.instanceUnreachable;
    await search.loadMore();
    var state = providers.read(videoSearchControllerProvider);
    expect(ids(state.videos), ['a']);
    expect(state.failure!.code, FailureCode.instanceUnreachable);

    // Con un fallo a la vista no se insiste solo.
    await search.loadMore();
    expect(videos.searched.length, 2);

    videos.error = null;
    await search.retry();
    state = providers.read(videoSearchControllerProvider);
    expect(ids(state.videos), ['a', 'b']);
    expect(state.failure, isNull);
    expect(videos.searched.last, ('algo', 2));
  });

  test('una búsqueda en blanco no hace nada', () async {
    final videos = FakeVideoRepository();
    final providers = container(videos);

    await providers.read(videoSearchControllerProvider.notifier).search('   ');

    expect(videos.searched, isEmpty);
  });

  test('Populares conserva la lista si falla al actualizar', () async {
    final videos = FakeVideoRepository(popularVideos: [video('a')]);
    final providers = container(videos);
    providers.listen(popularControllerProvider, (_, _) {});
    await pumpEventQueue();

    videos.error = FailureCode.instanceUnreachable;
    await providers.read(popularControllerProvider.notifier).load();

    final state = providers.read(popularControllerProvider);
    expect(ids(state.videos), ['a']);
    expect(state.failure, isNotNull);
    expect(state.loading, isFalse);
  });

  test('Populares se vuelve a pedir al cambiar de instancia', () async {
    final videos = FakeVideoRepository(popularVideos: [video('a')]);
    final providers = container(videos);
    providers.listen(popularControllerProvider, (_, _) {});
    await pumpEventQueue();

    videos.popularVideos = [video('b')];
    await providers
        .read(settingsControllerProvider.notifier)
        .setInstanceUrl('http://otra:3000');
    await pumpEventQueue();

    expect(ids(providers.read(popularControllerProvider).videos), ['b']);
  });
}
