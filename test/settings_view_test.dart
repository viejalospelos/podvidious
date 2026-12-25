import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';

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

void main() {
  testWidgets('actualizar yt-dlp ofrece reiniciar', (tester) async {
    final engine = FakeDownloadEngine()
      ..updateResult = Either.right((updated: true, version: '2027.1.1'));
    await pumpApp(tester, engine: engine);
    await openSettings(tester);

    await tapOn(tester, 'Actualizar');
    expect(find.textContaining('2027.1.1 descargado'), findsOneWidget);
    expect(find.text('Pendiente: 2027.1.1'), findsOneWidget);

    await tapOn(tester, 'Reiniciar');
    expect(engine.restarts, 1);
  });

  testWidgets('si la actualización falla, lo explica', (tester) async {
    final engine = FakeDownloadEngine()
      ..updateResult = Either.left(
        const Failure(FailureCode.updateNoEjsVersion),
      );
    await pumpApp(tester, engine: engine);
    await openSettings(tester);

    await tapOn(tester, 'Actualizar');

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
}
