import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/audio_quality.dart';

import 'fakes.dart';
import 'navigation_test.dart' show pumpApp;

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.text('Ajustes'));
  await tester.pumpAndSettle();
}

Future<void> tapOn(WidgetTester tester, String text) async {
  final target = find.text(text);
  await tester.scrollUntilVisible(
    target,
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> confirmUpdate(WidgetTester tester) async {
  await tapOn(tester, 'Actualizar');
  await tester.tap(find.text('Descargar'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('«Licencias» abre la página y «atrás» la cierra', (tester) async {
    await pumpApp(tester);
    await openSettings(tester);
    await tapOn(tester, 'Licencias');

    expect(find.byType(LicensePage), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsNothing);
  });

  testWidgets('actualizar yt-dlp ofrece reiniciar', (tester) async {
    final engine = FakeDownloadEngine()
      ..updateResult = Either.right((updated: true, version: '2027.1.1'));
    await pumpApp(tester, engine: engine);
    await openSettings(tester);

    await confirmUpdate(tester);
    expect(find.textContaining('2027.1.1 descargado'), findsOneWidget);
    expect(find.text('Pendiente: 2027.1.1'), findsOneWidget);

    await tapOn(tester, 'Reiniciar');
    expect(engine.restarts, 1);
  });

  testWidgets('sin confirmar no se descarga nada', (tester) async {
    final engine = FakeDownloadEngine();
    await pumpApp(tester, engine: engine);
    await openSettings(tester);

    await tapOn(tester, 'Actualizar');
    expect(find.textContaining('pypi.org'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(engine.updates, 0);
  });

  testWidgets('si la actualización falla, lo explica', (tester) async {
    final engine = FakeDownloadEngine()
      ..updateResult = Either.left(
        const Failure(FailureCode.updateNoEjsVersion),
      );
    await pumpApp(tester, engine: engine);
    await openSettings(tester);

    await confirmUpdate(tester);

    expect(find.textContaining('yt-dlp-ejs'), findsOneWidget);
    expect(find.text('Reiniciar'), findsNothing);
  });

  testWidgets('probar la instancia dice su versión', (tester) async {
    final instance = FakeInstanceRepository();
    await pumpApp(tester, instance: instance);
    await openSettings(tester);

    await tapOn(tester, 'Probar');

    expect(instance.checked, ['http://casa:3000']);
    expect(find.text('Conectado: Invidious 2026.1.1'), findsOneWidget);
  });

  MaterialApp app(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp));

  testWidgets('elegir interfaz clara, oscura o automática', (tester) async {
    await pumpApp(tester);
    await openSettings(tester);
    expect(app(tester).themeMode, ThemeMode.system);

    await tapOn(tester, 'Oscura');
    expect(app(tester).themeMode, ThemeMode.dark);
    await tapOn(tester, 'Clara');
    expect(app(tester).themeMode, ThemeMode.light);
    await tapOn(tester, 'Automática');
    expect(app(tester).themeMode, ThemeMode.system);
  });

  testWidgets('elegir el color principal cambia el tema', (tester) async {
    await pumpApp(tester);
    await openSettings(tester);
    final before = app(tester).theme!.colorScheme.primary;

    await tapOn(tester, 'Color principal');
    await tester.tap(find.byKey(const ValueKey(0xFF2196F3)));
    await tester.pumpAndSettle();

    final expected = ColorScheme.fromSeed(seedColor: const Color(0xFF2196F3));
    expect(app(tester).theme!.colorScheme.primary, expected.primary);
    expect(app(tester).theme!.colorScheme.primary, isNot(before));
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('la calidad va de baja a alta, con baja por defecto', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSettings(tester);
    final help = find.textContaining(
      'más que suficiente para escuchar podcasts',
    );
    await tester.scrollUntilVisible(
      help,
      200,
      scrollable: find.byType(Scrollable).last,
    );

    final selector = tester.widget<SegmentedButton<AudioQuality>>(
      find.byType(SegmentedButton<AudioQuality>),
    );
    expect(selector.segments.map((s) => s.value), [
      AudioQuality.low,
      AudioQuality.medium,
      AudioQuality.high,
    ]);
    expect(selector.selected, {AudioQuality.low});
  });
}
