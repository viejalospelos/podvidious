import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podtube/app/my_app.dart';
import 'package:podtube/app/providers.dart';

import 'fakes.dart';

Future<void> pumpApp(WidgetTester tester, {required bool hasSession}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        audioHandlerProvider.overrideWithValue(FakeAudioHandler()),
        downloadEngineProvider.overrideWithValue(FakeDownloadEngine()),
        hasSessionProvider.overrideWithValue(hasSession),
      ],
      child: const MyApp(),
    ),
  );
  await tester.pumpAndSettle();
}

List<String> tabLabels(WidgetTester tester) => tester
    .widgetList<NavigationDestination>(find.byType(NavigationDestination))
    .map((destination) => destination.label)
    .toList();

void main() {
  testWidgets('sin sesión: Populares, Cola y Ajustes', (tester) async {
    await pumpApp(tester, hasSession: false);

    expect(tabLabels(tester), ['Populares', 'Cola', 'Ajustes']);
    expect(find.widgetWithText(AppBar, 'Populares'), findsOneWidget);
  });

  testWidgets('con sesión: Novedades sustituye a Populares', (tester) async {
    await pumpApp(tester, hasSession: true);

    expect(tabLabels(tester), [
      'Novedades',
      'Listas',
      'Canales',
      'Cola',
      'Ajustes',
    ]);
    expect(find.widgetWithText(AppBar, 'Novedades'), findsOneWidget);
  });

  testWidgets('el buscador se abre sin perder la barra inferior', (
    tester,
  ) async {
    await pumpApp(tester, hasSession: false);
    await tester.tap(find.byTooltip('Buscar'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Buscar'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('cambiar de pestaña', (tester) async {
    await pumpApp(tester, hasSession: false);
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Configuración'), findsOneWidget);
    expect(find.textContaining('yt-dlp 2026.1.1'), findsOneWidget);
  });
}
