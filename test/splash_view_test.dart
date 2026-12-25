import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podvidious/app/presentation/modules/splash/views/splash_view.dart';

/// La ventana del Mi A3: 360×732 puntos, sin la barra de navegación.
const window = Size(720, 1464);

void main() {
  testWidgets('el icono queda centrado, también si la ventana tarda', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = Size.zero;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SplashView(),
      ),
    );

    tester.view.physicalSize = window;
    await tester.pump();

    expect(tester.getCenter(find.byType(Image)), const Offset(180, 366));
    // La barra, bastante más abajo.
    expect(
      tester.getCenter(find.byType(LinearProgressIndicator)).dy,
      closeTo(628, 4),
    );
  });

  testWidgets('usa el fondo de la app según el tema del móvil', (tester) async {
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    for (final brightness in Brightness.values) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: SplashView(),
        ),
      );

      final background = tester.widget<ColoredBox>(
        find
            .descendant(
              of: find.byType(SplashView),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      // Si cambia el color de la app, hay que cambiar el del arranque.
      expect(
        background.color,
        ThemeData(
          colorSchemeSeed: Colors.deepOrange,
          brightness: brightness,
        ).scaffoldBackgroundColor,
      );
    }
  });
}
