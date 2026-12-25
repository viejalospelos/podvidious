import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/video_availability.dart';

import 'fakes.dart';
import 'navigation_test.dart' show pumpApp;

void main() {
  testWidgets('Novedades carga páginas hasta que no hay más', (tester) async {
    final videos = FakeVideoRepository(
      feedPages: [
        [video('a')],
        [video('b')],
      ],
    );
    await pumpApp(tester, hasSession: true, videos: videos);
    await tester.pumpAndSettle();

    expect(find.text('Vídeo a'), findsOneWidget);
    expect(find.text('Vídeo b'), findsOneWidget);
    expect(videos.feedRequested, [1, 2, 3]);
  });

  testWidgets('sin novedades lo dice, y si falla se reintenta', (tester) async {
    final videos = FakeVideoRepository()
      ..error = FailureCode.instanceUnreachable;
    await pumpApp(tester, hasSession: true, videos: videos);

    videos.error = null;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.textContaining('No hay novedades'), findsOneWidget);
  });

  testWidgets('sin duración en el feed no se marca y se consulta al pulsar', (
    tester,
  ) async {
    final videos = FakeVideoRepository(
      feedPages: [
        [video('corto', duration: Duration.zero, partial: true)],
      ],
    )..reason = VideoAvailability.available;
    await pumpApp(tester, hasSession: true, videos: videos);
    await tester.pumpAndSettle();
    expect(find.text('No disponible'), findsNothing);

    await tester.tap(find.text('Vídeo corto'));
    await tester.pumpAndSettle();

    // Resulta que sí se puede: ni aviso ni diálogo.
    expect(videos.asked, ['corto']);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Reproducir'), findsOneWidget);
    expect(find.text('Añadir a la cola'), findsOneWidget);
  });

  testWidgets('si la ficha dice que no está, lo explica', (tester) async {
    final videos = FakeVideoRepository(
      feedPages: [
        [video('pronto', duration: Duration.zero, partial: true)],
      ],
    );
    await pumpApp(tester, hasSession: true, videos: videos);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Vídeo pronto'));
    await tester.pumpAndSettle();

    expect(find.textContaining('no se ha emitido'), findsOneWidget);
  });
}
