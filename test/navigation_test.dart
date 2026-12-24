import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podtube/app/my_app.dart';
import 'package:podtube/app/providers.dart';
import 'package:podtube/app/application/models/app_settings.dart';

import 'fakes.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  bool hasSession = false,
  String? instanceUrl = 'http://casa:3000',
  FakeInstanceRepository? instance,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        audioHandlerProvider.overrideWithValue(FakeAudioHandler()),
        downloadEngineProvider.overrideWithValue(FakeDownloadEngine()),
        hasSessionProvider.overrideWithValue(hasSession),
        initialSettingsProvider.overrideWithValue(
          AppSettings(instanceUrl: instanceUrl),
        ),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        instanceRepositoryProvider.overrideWithValue(
          instance ?? FakeInstanceRepository(),
        ),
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

  testWidgets('primer arranque: pide la instancia y entra al conectar', (
    tester,
  ) async {
    final instance = FakeInstanceRepository();
    await pumpApp(tester, instanceUrl: null, instance: instance);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.enterText(find.byType(TextField), '192.168.1.10:3000/');
    await tester.tap(find.text('Probar y guardar'));
    await tester.pumpAndSettle();

    expect(instance.checked, ['http://192.168.1.10:3000']);
    expect(find.widgetWithText(AppBar, 'Populares'), findsOneWidget);
  });

  testWidgets('si la instancia falla, se queda y lo explica', (tester) async {
    await pumpApp(
      tester,
      instanceUrl: null,
      instance: FakeInstanceRepository(error: 'Sin conexión'),
    );

    await tester.enterText(find.byType(TextField), 'casa:3000');
    await tester.tap(find.text('Probar y guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Sin conexión'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
