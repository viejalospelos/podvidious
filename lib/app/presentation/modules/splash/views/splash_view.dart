import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Continúa la pantalla de arranque de Android (el icono en el mismo sitio y
/// tamaño) mientras la app se prepara, con una barra de carga.
class SplashView extends StatelessWidget {
  const SplashView({super.key, this.error});

  /// La cara en su círculo blanco, como el icono del lanzador.
  static const icon = AssetImage('assets/icon/splash.png');
  static const red = Color(0xFFE53935);

  /// Los fondos de la app en cada modo; los mismos que `splash_background`.
  static const lightBackground = Color(0xFFFFF8F6);
  static const darkBackground = Color(0xFF1A110F);

  /// El mismo lado que `splash_icon` en Android.
  static const _side = 144.0;

  /// Si no se pudo arrancar.
  final Object? error;

  @override
  Widget build(BuildContext context) {
    // Sigue el tema del móvil, como el resto de la app.
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final overlay = dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay.copyWith(statusBarColor: Colors.transparent),
      child: ColoredBox(
        color: dark ? darkBackground : lightBackground,
        // Android (hasta la versión 11) centra el icono en la ventana, sin la
        // barra de navegación: lo mismo que aquí. Al alinear en vez de calcular
        // posiciones, se recoloca solo cuando la ventana toma su tamaño.
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Image(image: icon, width: _side, height: _side),
            // Abajo, lejos del icono y sin moverlo de su sitio.
            Align(
              alignment: const Alignment(0, 0.72),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: error == null
                    ? const SizedBox(
                        width: 140,
                        child: LinearProgressIndicator(
                          color: red,
                          backgroundColor: Color(0x22E53935),
                        ),
                      )
                    : Text(
                        '$error',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: dark ? Colors.white70 : Colors.black87,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
