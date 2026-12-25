import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/channel.dart';

import 'fakes.dart';
import 'navigation_test.dart' show pumpApp;

const channel = Channel(id: 'UC1', name: 'Mi canal');

Future<void> openChannels(
  WidgetTester tester,
  FakeChannelRepository channels,
) async {
  await pumpApp(tester, hasSession: true, channels: channels);
  await tester.tap(find.text('Canales'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lista los canales y abre sus vídeos', (tester) async {
    final channels = FakeChannelRepository(
      channels: [channel],
      pages: [
        [video('a')],
        [video('b')],
      ],
    );
    await openChannels(tester, channels);
    // Sin avatar se ve la inicial.
    expect(find.text('M'), findsOneWidget);

    await tester.tap(find.text('Mi canal'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Mi canal'), findsOneWidget);
    expect(find.text('Vídeo a'), findsOneWidget);
    expect(find.text('Vídeo b'), findsOneWidget);
    expect(channels.requested, [null, '1']);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('desde un canal, el buscador vuelve a él', (tester) async {
    final channels = FakeChannelRepository(channels: [channel]);
    await openChannels(tester, channels);
    await tester.tap(find.text('Mi canal'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Buscar'));
    await tester.pumpAndSettle();
    expect(find.text('Buscar vídeos'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Mi canal'), findsOneWidget);
  });

  testWidgets('sin suscripciones lo dice', (tester) async {
    await openChannels(tester, FakeChannelRepository());

    expect(find.text('No estás suscrito a ningún canal'), findsOneWidget);
  });

  testWidgets('con la sesión caducada lo explica y deja reintentar', (
    tester,
  ) async {
    final channels = FakeChannelRepository(channels: [channel])
      ..error = FailureCode.sessionExpired;
    await openChannels(tester, channels);
    expect(find.textContaining('La sesión ya no es válida'), findsOneWidget);

    channels.error = null;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('Mi canal'), findsOneWidget);
  });

  testWidgets('mezcla los directos grabados y los etiqueta', (tester) async {
    final channels = FakeChannelRepository(
      channels: [channel],
      pages: [
        [video('nuevo', published: DateTime(2026, 3))],
      ],
      streams: [
        [video('directo', published: DateTime(2026, 2), recorded: true)],
      ],
    );
    await openChannels(tester, channels);
    await tester.tap(find.text('Mi canal'));
    await tester.pumpAndSettle();

    expect(find.text('Vídeo nuevo'), findsOneWidget);
    expect(find.text('Vídeo directo'), findsOneWidget);
    expect(find.text('Directo'), findsOneWidget);
  });

  testWidgets('lo que no tiene duración explica por qué al pulsarlo', (
    tester,
  ) async {
    final videos = FakeVideoRepository();
    final channels = FakeChannelRepository(
      channels: [channel],
      streams: [
        [video('pronto', duration: Duration.zero)],
      ],
    );
    await pumpApp(tester, hasSession: true, channels: channels, videos: videos);
    await tester.tap(find.text('Canales'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mi canal'));
    await tester.pumpAndSettle();
    expect(find.text('No disponible'), findsOneWidget);

    await tester.tap(find.text('Vídeo pronto'));
    await tester.pumpAndSettle();

    expect(videos.asked, ['pronto']);
    expect(find.text('Todavía no se puede escuchar'), findsOneWidget);
    expect(find.textContaining('no se ha emitido'), findsOneWidget);
  });
}
