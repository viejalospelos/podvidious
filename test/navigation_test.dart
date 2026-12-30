import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/my_app.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/application/models/app_settings.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/modules/settings/views/widgets/language_card.dart';
import 'package:podvidious/app/application/models/session.dart';

import 'fakes.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  bool hasSession = false,
  String? instanceUrl = 'http://casa:3000',
  FakeInstanceRepository? instance,
  FakeSessionRepository? sessions,
  FakeDownloadEngine? engine,
  AppLocale locale = AppLocale.es,
  String? languageCode,
  FakeVideoRepository? videos,
  FakeChannelRepository? channels,
  FakePlaylistRepository? playlists,
  FakeQueueRepository? queue,
  FakeAudioHandler? audio,
}) async {
  LocaleSettings.setLocaleSync(locale);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        audioHandlerProvider.overrideWithValue(audio ?? FakeAudioHandler()),
        playbackPositionProvider.overrideWith(
          (ref) => Stream.value(Duration.zero),
        ),
        queueRepositoryProvider.overrideWithValue(
          queue ?? FakeQueueRepository(),
        ),
        audioFilesProvider.overrideWithValue(FakeAudioFiles()),
        downloadEngineProvider.overrideWithValue(
          engine ?? FakeDownloadEngine(),
        ),
        sessionRepositoryProvider.overrideWithValue(
          sessions ?? FakeSessionRepository(),
        ),
        initialSessionProvider.overrideWithValue(
          hasSession
              ? const Session(token: 't', sessionId: 's', username: 'pepe')
              : null,
        ),
        initialSettingsProvider.overrideWithValue(
          AppSettings(instanceUrl: instanceUrl, languageCode: languageCode),
        ),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        playlistRepositoryProvider.overrideWithValue(
          playlists ?? FakePlaylistRepository(),
        ),
        channelRepositoryProvider.overrideWithValue(
          channels ?? FakeChannelRepository(),
        ),
        videoRepositoryProvider.overrideWithValue(
          videos ?? FakeVideoRepository(),
        ),
        instanceRepositoryProvider.overrideWithValue(
          instance ?? FakeInstanceRepository(),
        ),
      ],
      child: TranslationProvider(child: const MyApp()),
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

    expect(find.text('Buscar vídeos'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('«atrás» sale de la app aunque otra pestaña tenga algo abierto', (
    tester,
  ) async {
    var exits = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') exits++;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await pumpApp(tester, hasSession: false);
    await tester.tap(find.byTooltip('Buscar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cola'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    expect(exits, 1);

    // En su pestaña, «atrás» sigue cerrando lo abierto.
    await tester.tap(find.text('Populares'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Buscar vídeos'), findsNothing);
    expect(exits, 1);
  });

  testWidgets('cambiar de pestaña', (tester) async {
    await pumpApp(tester, hasSession: false);
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Configuración'), findsOneWidget);
    // La última tarjeta queda fuera de la pantalla.
    final engine = find.textContaining('yt-dlp 2026.1.1');
    await tester.scrollUntilVisible(
      engine,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(engine, findsOneWidget);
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
      instance: FakeInstanceRepository(error: FailureCode.instanceUnreachable),
    );

    await tester.enterText(find.byType(TextField), 'casa:3000');
    await tester.tap(find.text('Probar y guardar'));
    await tester.pumpAndSettle();

    expect(find.textContaining('No se pudo conectar'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('iniciar y cerrar sesión cambia las pestañas', (tester) async {
    final sessions = FakeSessionRepository();
    await pumpApp(tester, sessions: sessions);
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(sessions.started, 'http://casa:3000');

    sessions.incoming.add(Uri.parse('podvidious://auth?token=x'));
    await tester.pumpAndSettle();
    expect(find.text('Sesión iniciada como pepe'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Configuración'), findsOneWidget);
    expect(tabLabels(tester), hasLength(5));

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(tabLabels(tester), ['Populares', 'Cola', 'Ajustes']);
  });

  testWidgets('cambiar el idioma traduce la interfaz y avisa al nativo', (
    tester,
  ) async {
    final engine = FakeDownloadEngine();
    await pumpApp(tester, engine: engine);
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();

    Future<void> choose(String language) async {
      final row = find.descendant(
        of: find.byType(LanguageCard),
        matching: find.byType(ListTile),
      );
      await tester.scrollUntilVisible(
        row,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(language),
        ),
      );
      await tester.pumpAndSettle();
    }

    await choose('English');

    expect(tabLabels(tester), ['Popular', 'Queue', 'Settings']);
    expect(engine.language, 'en');

    await choose('Automatic');
    expect(engine.language, isNull);
  });

  testWidgets('un idioma guardado desconocido marca «Automático»', (
    tester,
  ) async {
    await pumpApp(tester, languageCode: 'system');
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();

    final row = find.descendant(
      of: find.byType(LanguageCard),
      matching: find.byType(ListTile),
    );
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();

    final group = tester.widget<RadioGroup<String>>(
      find.byType(RadioGroup<String>),
    );
    expect(group.groupValue, '');
  });

  test('un idioma sin traducción cae en inglés', () {
    expect(AppLocaleUtils.parse('fr'), AppLocale.en);
    expect(AppLocaleUtils.parse('es-ES'), AppLocale.es);
  });
}
