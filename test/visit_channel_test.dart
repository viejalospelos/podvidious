import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/channel.dart';

import 'fakes.dart';
import 'navigation_test.dart' show pumpApp;

/// Los vídeos de `video()` son del canal con id `UC`.
const channel = Channel(id: 'UC', name: 'Canal');

Future<void> visitFromFirstTab(WidgetTester tester) async {
  await tester.tap(find.text('Vídeo a'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Visitar canal'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('visitar el canal y volver, también sin sesión', (tester) async {
    await pumpApp(
      tester,
      videos: FakeVideoRepository(popularVideos: [video('a')]),
      channels: FakeChannelRepository(
        pages: [
          [video('b')],
        ],
      ),
    );

    await visitFromFirstTab(tester);

    expect(find.widgetWithText(AppBar, 'Canal'), findsOneWidget);
    expect(find.text('Vídeo b'), findsOneWidget);
    // Sin sesión no hay suscripciones.
    expect(find.text('Suscribirse'), findsNothing);
    // Dentro del canal no se ofrece visitarlo otra vez.
    await tester.tap(find.text('Vídeo b'));
    await tester.pumpAndSettle();
    expect(find.text('Reproducir'), findsOneWidget);
    expect(find.text('Visitar canal'), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Populares'), findsOneWidget);
  });

  testWidgets('suscribirse, y darse de baja con confirmación', (tester) async {
    final channels = FakeChannelRepository(
      pages: [
        [video('b')],
      ],
    );
    final videos = FakeVideoRepository(
      feedPages: [
        [video('a')],
      ],
    );
    await pumpApp(tester, hasSession: true, videos: videos, channels: channels);
    await tester.pumpAndSettle();
    await visitFromFirstTab(tester);

    await tester.tap(find.text('Suscribirse'));
    await tester.pumpAndSettle();
    expect(channels.channels.map((c) => c.id), ['UC']);

    await tester.tap(find.text('Darse de baja'));
    await tester.pumpAndSettle();
    expect(find.text('¿Darte de baja de «Canal»?'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(channels.channels, isNotEmpty);

    await tester.tap(find.text('Darse de baja'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Darse de baja'));
    await tester.pumpAndSettle();

    expect(channels.channels, isEmpty);
    expect(find.text('Suscribirse'), findsOneWidget);
  });

  testWidgets('si no hay permiso, lo explica', (tester) async {
    final channels = FakeChannelRepository(channels: [channel])
      ..writeError = FailureCode.missingPermission;
    await pumpApp(tester, hasSession: true, channels: channels);
    await tester.tap(find.text('Canales'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Canal'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Darse de baja'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Darse de baja'));
    await tester.pumpAndSettle();

    expect(find.textContaining('no tiene permiso'), findsOneWidget);
    expect(channels.channels, isNotEmpty);
  });
}
