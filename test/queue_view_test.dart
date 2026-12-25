import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/queue_item.dart';

import 'fakes.dart';
import 'navigation_test.dart' show pumpApp;

/// Con indicadores de progreso en marcha `pumpAndSettle` no termina.
Future<void> advance(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> openQueue(WidgetTester tester) async {
  await tester.tap(find.text('Cola'));
  await advance(tester);
}

void main() {
  testWidgets('«Reproducir» enseña el progreso y suena al terminar', (
    tester,
  ) async {
    final engine = FakeDownloadEngine();
    final audio = FakeAudioHandler();
    await pumpApp(
      tester,
      engine: engine,
      audio: audio,
      videos: FakeVideoRepository(popularVideos: [video('a')]),
    );
    await tester.tap(find.text('Vídeo a'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reproducir'));
    await advance(tester);
    expect(find.text('Preparando…'), findsOneWidget);

    engine.advance(1, 45);
    await advance(tester);
    expect(find.text('45 %'), findsOneWidget);

    engine.complete(1);
    await advance(tester);
    expect(find.text('45 %'), findsNothing);
    expect(audio.played, ['a']);
    expect(find.byType(Slider), findsOneWidget);
  });

  testWidgets('añadir desde la lista y verlo en la cola', (tester) async {
    await pumpApp(
      tester,
      videos: FakeVideoRepository(popularVideos: [video('a')]),
    );
    await tester.tap(find.text('Vídeo a'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Añadir a la cola'));
    await tester.pumpAndSettle();
    expect(find.text('Añadido a la cola'), findsOneWidget);

    await openQueue(tester);

    // Ya se está descargando en segundo plano.
    expect(find.text('Vídeo a'), findsOneWidget);
    expect(find.text('Preparando…'), findsOneWidget);
  });

  testWidgets('quitar deslizando y vaciar pidiendo confirmación', (
    tester,
  ) async {
    final queue = FakeQueueRepository([
      QueueItem(video('a'), audio: audioFile('a')),
      QueueItem(video('b')),
    ]);
    await pumpApp(tester, queue: queue);
    // El segundo se está descargando: hay un progreso en marcha.
    await advance(tester);
    await openQueue(tester);
    expect(find.text('Descargado · 5 MB'), findsOneWidget);

    await tester.drag(find.text('Vídeo b'), const Offset(-600, 0));
    await advance(tester);
    await advance(tester);
    expect(queue.items.map((i) => i.id), ['a']);

    await tester.tap(find.byTooltip('Vaciar la cola'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(queue.items, isNotEmpty);

    await tester.tap(find.byTooltip('Vaciar la cola'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vaciar'));
    await tester.pumpAndSettle();
    expect(queue.items, isEmpty);
    expect(find.text('La cola está vacía'), findsOneWidget);
  });

  testWidgets('sin audio: aviso y marca sobre la miniatura', (tester) async {
    final engine = FakeDownloadEngine();
    await pumpApp(
      tester,
      engine: engine,
      videos: FakeVideoRepository(popularVideos: [video('a')]),
    );
    await tester.tap(find.text('Vídeo a'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reproducir'));
    await advance(tester);

    engine.fail(1, FailureCode.noAudio);
    await tester.pumpAndSettle();

    expect(find.text('Audio no disponible'), findsOneWidget);
    expect(find.text('Este vídeo no tiene audio disponible.'), findsOneWidget);
  });

  testWidgets('arrastrar el tercero a la posición 2 lo descarga', (
    tester,
  ) async {
    final engine = FakeDownloadEngine();
    final queue = FakeQueueRepository([
      QueueItem(video('a'), audio: audioFile('a')),
      QueueItem(video('b'), audio: audioFile('b')),
      QueueItem(video('c')),
    ]);
    await pumpApp(tester, queue: queue, engine: engine);
    await openQueue(tester);
    expect(engine.enqueued, isEmpty);

    final handles = find.byIcon(Icons.drag_handle);
    final distance =
        tester.getCenter(handles.at(1)).dy - tester.getCenter(handles.at(2)).dy;
    final gesture = await tester.startGesture(tester.getCenter(handles.at(2)));
    await tester.pump(const Duration(milliseconds: 100));
    // En pasos, como un dedo, para que la lista vaya recolocando.
    for (var step = 0; step < 10; step++) {
      await gesture.moveBy(Offset(0, distance / 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await advance(tester);
    await advance(tester);

    expect(queue.items.map((i) => i.id), ['a', 'c', 'b']);
    expect([for (final (id, _, _) in engine.enqueued) id], ['c']);
  });
}
