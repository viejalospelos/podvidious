import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/video_availability.dart';

import 'fakes.dart';
import 'navigation_test.dart' show pumpApp;

Future<void> search(WidgetTester tester, String query) async {
  await tester.tap(find.byTooltip('Buscar'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), query);
  await tester.testTextInput.receiveAction(TextInputAction.search);
}

void main() {
  testWidgets('Populares muestra los vídeos de la instancia', (tester) async {
    final published = DateTime.now().subtract(const Duration(days: 3));
    await pumpApp(
      tester,
      videos: FakeVideoRepository(
        popularVideos: [video('a', published: published)],
      ),
    );

    expect(find.text('Vídeo a'), findsOneWidget);
    expect(find.text('1:02:03'), findsOneWidget);
    expect(find.text('hace 3 días'), findsOneWidget);
  });

  testWidgets('si Populares falla se puede reintentar', (tester) async {
    final videos = FakeVideoRepository(popularVideos: [video('a')])
      ..error = FailureCode.instanceUnreachable;
    await pumpApp(tester, videos: videos);
    expect(find.textContaining('No se pudo conectar'), findsOneWidget);

    videos.error = null;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('Vídeo a'), findsOneWidget);
  });

  testWidgets('la búsqueda pide más páginas hasta que no hay', (tester) async {
    final videos = FakeVideoRepository(
      pages: [
        [video('a'), video('b')],
        // La segunda repite uno de la primera.
        [video('b'), video('c')],
      ],
    );
    await pumpApp(tester, videos: videos);
    await search(tester, ' flutter ');
    await tester.pumpAndSettle();

    expect(videos.searched, [('flutter', 1), ('flutter', 2), ('flutter', 3)]);
    expect(find.text('Vídeo b'), findsOneWidget);
    expect(find.text('Vídeo c'), findsOneWidget);
  });

  testWidgets('búsqueda sin resultados', (tester) async {
    await pumpApp(tester);
    await search(tester, 'nada');
    await tester.pumpAndSettle();

    expect(find.text('Sin resultados'), findsOneWidget);
  });

  testWidgets('marca los directos y los estrenos en vez de la duración', (
    tester,
  ) async {
    await pumpApp(
      tester,
      videos: FakeVideoRepository(
        popularVideos: [video('a', live: true), video('b', upcoming: true)],
      ),
    );

    expect(find.text('En directo'), findsOneWidget);
    expect(find.text('Próximamente'), findsOneWidget);
    expect(find.text('1:02:03'), findsNothing);
  });

  testWidgets('pulsar un vídeo ofrece reproducir o encolar', (tester) async {
    await pumpApp(
      tester,
      videos: FakeVideoRepository(popularVideos: [video('a')]),
    );

    await tester.tap(find.text('Vídeo a'));
    await tester.pump();

    expect(find.text('Reproducir'), findsOneWidget);
    expect(find.text('Añadir a la cola'), findsOneWidget);
  });

  testWidgets('pulsar un directo avisa sin consultar nada', (tester) async {
    final videos = FakeVideoRepository(popularVideos: [video('a', live: true)]);
    await pumpApp(tester, videos: videos);

    await tester.tap(find.text('Vídeo a'));
    await tester.pumpAndSettle();

    expect(videos.asked, isEmpty);
    expect(find.textContaining('no hace streaming'), findsOneWidget);
    await tester.tap(find.text('Entendido'));
    await tester.pumpAndSettle();
    expect(find.textContaining('no hace streaming'), findsNothing);
  });

  testWidgets('las visualizaciones van en una etiqueta, si hay dato', (
    tester,
  ) async {
    await pumpApp(
      tester,
      videos: FakeVideoRepository(
        popularVideos: [video('a', views: 7047), video('b', views: 0)],
      ),
    );

    expect(find.text('7K'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    expect(find.textContaining('visualizaciones'), findsNothing);
  });

  testWidgets('con 0 visualizaciones se consulta, y avisa si es de miembros', (
    tester,
  ) async {
    final videos = FakeVideoRepository(popularVideos: [video('a', views: 0)])
      ..reason = VideoAvailability.membersOnly;
    await pumpApp(tester, videos: videos);

    await tester.tap(find.text('Vídeo a'));
    await tester.pumpAndSettle();

    expect(videos.asked, ['a']);
    expect(find.text('Solo para miembros'), findsOneWidget);
    expect(find.textContaining('pagan la suscripción'), findsOneWidget);
  });

  testWidgets('con visualizaciones no se consulta nada', (tester) async {
    final videos = FakeVideoRepository(popularVideos: [video('a', views: 5)]);
    await pumpApp(tester, videos: videos);

    await tester.tap(find.text('Vídeo a'));
    await tester.pump();

    expect(videos.asked, isEmpty);
    expect(find.text('Reproducir'), findsOneWidget);
    expect(find.text('Añadir a la cola'), findsOneWidget);
  });
}
