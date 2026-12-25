import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/playlist.dart';
import 'package:podvidious/app/application/models/queue_item.dart';
import 'package:podvidious/app/application/models/session.dart';
import 'package:podvidious/app/application/services/save_as_playlist.dart';
import 'package:podvidious/app/presentation/global/widgets/thumbnail.dart';
import 'package:podvidious/app/presentation/global/widgets/video_tile.dart';

import 'fakes.dart';
import 'navigation_test.dart' show pumpApp;

const session = Session(token: 't', sessionId: 's', username: 'pepe');

FakeQueueRepository queueWith(List<String> ids) => FakeQueueRepository([
  for (final id in ids) QueueItem(video(id), audio: audioFile(id)),
]);

void main() {
  test('guarda en orden y sigue aunque uno falle', () async {
    final lists = FakePlaylistRepository()..rejected.add('b');
    final progress = <int>[];

    final result = await saveAsPlaylist(
      lists,
      'http://casa',
      session,
      title: 'Coche',
      videoIds: ['a', 'b', 'c'],
      onProgress: progress.add,
    );

    expect((result as Right).value, 1);
    expect(lists.addedVideos, ['a', 'c']);
    expect(progress, [1, 2, 3]);
  });

  test('si no se puede crear la lista, no añade nada', () async {
    final lists = FakePlaylistRepository()
      ..error = FailureCode.missingPermission;

    final result = await saveAsPlaylist(
      lists,
      'http://casa',
      session,
      title: 'Coche',
      videoIds: ['a'],
    );

    expect(result, isA<Left>());
    expect(lists.addedVideos, isEmpty);
  });

  testWidgets('guardar la cola pide un nombre y avisa', (tester) async {
    final lists = FakePlaylistRepository();
    await pumpApp(
      tester,
      hasSession: true,
      playlists: lists,
      queue: queueWith(['a', 'b']),
    );
    await tester.tap(find.text('Cola'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Guardar como lista'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Para el coche ');
    await tester.pump();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(lists.created, ['Para el coche']);
    expect(lists.addedVideos, ['a', 'b']);
    expect(find.text('Lista «Para el coche» guardada'), findsOneWidget);
  });

  testWidgets('propone un nombre con la fecha y la hora, seleccionado', (
    tester,
  ) async {
    final lists = FakePlaylistRepository();
    await pumpApp(
      tester,
      hasSession: true,
      playlists: lists,
      queue: queueWith(['a']),
    );
    await tester.tap(find.text('Cola'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.save_outlined));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField)).controller!;
    expect(field.text, matches(r'^mi_lista_\d{6}_\d{6}$'));
    expect(field.selection.textInside(field.text), field.text);

    // Sin tocar nada se guarda con ese nombre.
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(lists.created, [field.text]);
  });

  testWidgets('sin sesión no se puede guardar la cola', (tester) async {
    await pumpApp(tester, queue: queueWith(['a']));
    await tester.tap(find.text('Cola'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Guardar como lista'), findsNothing);
    expect(find.byTooltip('Vaciar la cola'), findsOneWidget);
  });

  testWidgets('una lista entera se encola, se reproduce y se borra', (
    tester,
  ) async {
    final lists = FakePlaylistRepository(
      lists: const [Playlist(id: 'IVPL1', title: 'Coche', videoCount: 2)],
      pages: [
        [video('a')],
        [video('b'), video('directo', live: true)],
      ],
    );
    final queue = queueWith(['x']);
    final audio = FakeAudioHandler();
    await pumpApp(
      tester,
      hasSession: true,
      playlists: lists,
      queue: queue,
      audio: audio,
    );
    await tester.tap(find.text('Listas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coche'));
    await tester.pumpAndSettle();

    // Con descargas en marcha hay progresos girando: no vale `pumpAndSettle`.
    Future<void> advance() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.tap(find.text('Encolar'));
    await advance();
    // El directo se queda fuera.
    expect(queue.items.map((i) => i.id), ['x', 'a', 'b']);
    expect(find.text('2 vídeos añadidos a la cola'), findsOneWidget);

    await tester.tap(find.text('Reproducir'));
    await advance();
    expect(queue.items.map((i) => i.id), ['a', 'b']);

    await tester.tap(find.byTooltip('Borrar lista'));
    await advance();
    expect(find.text('¿Borrar «Coche»?'), findsOneWidget);
    // Cancelando no se borra nada.
    await tester.tap(find.text('Cancelar'));
    await advance();
    expect(lists.deletedLists, isEmpty);

    await tester.tap(find.byTooltip('Borrar lista'));
    await advance();
    await tester.tap(find.text('Borrar'));
    await advance();

    expect(lists.deletedLists, ['IVPL1']);
    expect(find.text('2 vídeos'), findsOneWidget);
  });

  testWidgets('en una lista se marca lo que suena, y avanza con la cola', (
    tester,
  ) async {
    final engine = FakeDownloadEngine();
    final audio = FakeAudioHandler();
    await pumpApp(
      tester,
      hasSession: true,
      engine: engine,
      audio: audio,
      playlists: FakePlaylistRepository(
        lists: const [Playlist(id: 'IVPL1', title: 'Coche', videoCount: 2)],
        pages: [
          [video('a'), video('b')],
        ],
      ),
    );
    Future<void> advance() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    /// El título de la fila marcada.
    Finder marked(String title) => find.descendant(
      of: find.ancestor(
        of: find.byType(PlayingOverlay),
        matching: find.byType(VideoTile),
      ),
      matching: find.text(title),
    );

    await tester.tap(find.text('Listas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coche'));
    await tester.pumpAndSettle();
    expect(find.byType(PlayingOverlay), findsNothing);

    await tester.tap(find.text('Reproducir'));
    await advance();
    engine.complete(1);
    await advance();
    expect(marked('Vídeo a'), findsOneWidget);
    Finder icon(IconData data) => find.descendant(
      of: find.byType(PlayingOverlay),
      matching: find.byIcon(data),
    );
    expect(icon(PlayingOverlay.playingIcon), findsOneWidget);

    // En pausa cambia el icono; al seguir, vuelve.
    await audio.pause();
    await advance();
    expect(icon(PlayingOverlay.pausedIcon), findsOneWidget);
    await audio.play();
    await advance();
    expect(icon(PlayingOverlay.playingIcon), findsOneWidget);

    engine.complete(2);
    await advance();
    audio.finish();
    await advance();
    expect(marked('Vídeo b'), findsOneWidget);
    expect(find.byType(PlayingOverlay), findsOneWidget);
  });
}
