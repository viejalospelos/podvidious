import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/playlist.dart';

import 'fakes.dart';
import 'navigation_test.dart' show pumpApp;

const playlist = Playlist(id: 'IVPL1', title: 'Para el coche', videoCount: 2);

Future<void> openPlaylists(
  WidgetTester tester,
  FakePlaylistRepository playlists,
) async {
  await pumpApp(tester, hasSession: true, playlists: playlists);
  await tester.tap(find.text('Listas'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('enseña las listas y abre sus vídeos', (tester) async {
    final playlists = FakePlaylistRepository(
      lists: [playlist],
      pages: [
        [video('a'), video('b')],
        // La segunda página se solapa con la primera.
        [video('b'), video('c')],
      ],
    );
    await openPlaylists(tester, playlists);
    expect(find.text('2 vídeos'), findsOneWidget);

    await tester.tap(find.text('Para el coche'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Para el coche'), findsOneWidget);
    expect(find.text('Vídeo b'), findsOneWidget);
    expect(find.text('Vídeo c'), findsOneWidget);
    expect(playlists.requested, [('IVPL1', 1), ('IVPL1', 2), ('IVPL1', 3)]);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('2 vídeos'), findsOneWidget);
  });

  testWidgets('sin listas lo dice, y si falla se reintenta', (tester) async {
    final playlists = FakePlaylistRepository()
      ..error = FailureCode.instanceUnreachable;
    await openPlaylists(tester, playlists);
    expect(find.textContaining('No se pudo conectar'), findsOneWidget);

    playlists.error = null;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('No tienes listas guardadas'), findsOneWidget);
  });
}
