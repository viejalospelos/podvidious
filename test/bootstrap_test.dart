import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/bootstrap.dart';
import 'package:podvidious/app/application/models/app_settings.dart';
import 'package:podvidious/app/presentation/modules/splash/views/splash_view.dart';

import 'fakes.dart';

void main() {
  testWidgets('el arranque enseña la carga hasta que la app está lista', (
    tester,
  ) async {
    final ready = Completer<ProviderContainer>();
    await tester.pumpWidget(Bootstrap(initialize: () => ready.future));
    await tester.pump();

    expect(find.byType(SplashView), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    ready.complete(
      ProviderContainer.test(
        overrides: [
          audioHandlerProvider.overrideWithValue(FakeAudioHandler()),
          downloadEngineProvider.overrideWithValue(FakeDownloadEngine()),
          videoRepositoryProvider.overrideWithValue(FakeVideoRepository()),
          sessionRepositoryProvider.overrideWithValue(FakeSessionRepository()),
          queueRepositoryProvider.overrideWithValue(FakeQueueRepository()),
          settingsRepositoryProvider.overrideWithValue(
            FakeSettingsRepository(),
          ),
          initialSettingsProvider.overrideWithValue(
            const AppSettings(instanceUrl: 'http://casa'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SplashView), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('si no puede arrancar, lo dice en vez de quedarse cargando', (
    tester,
  ) async {
    await tester.pumpWidget(
      Bootstrap(initialize: () async => throw StateError('sin base de datos')),
    );
    await tester.pump();
    // Deja que corra la espera mínima, aquí de cero.
    await tester.pump(const Duration(milliseconds: 10));

    expect(find.textContaining('sin base de datos'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets(
    'la pantalla de arranque dura al menos lo pedido desde que se ve',
    (tester) async {
      final visible = Completer<void>();
      await tester.pumpWidget(
        Bootstrap(
          initialize: () async => ProviderContainer.test(
            overrides: [
              audioHandlerProvider.overrideWithValue(FakeAudioHandler()),
              downloadEngineProvider.overrideWithValue(FakeDownloadEngine()),
              videoRepositoryProvider.overrideWithValue(FakeVideoRepository()),
              sessionRepositoryProvider.overrideWithValue(
                FakeSessionRepository(),
              ),
              queueRepositoryProvider.overrideWithValue(FakeQueueRepository()),
              settingsRepositoryProvider.overrideWithValue(
                FakeSettingsRepository(),
              ),
              initialSettingsProvider.overrideWithValue(
                const AppSettings(instanceUrl: 'http://casa'),
              ),
            ],
          ),
          minimum: const Duration(seconds: 2),
          visible: visible.future,
        ),
      );

      // Lista enseguida, pero todavía no se ha visto nada: el tiempo no corre.
      await tester.pump(const Duration(seconds: 5));
      expect(find.byType(SplashView), findsOneWidget);

      visible.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1900));
      expect(find.byType(SplashView), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(find.byType(SplashView), findsNothing);
      expect(find.byType(NavigationBar), findsOneWidget);
    },
  );
}
