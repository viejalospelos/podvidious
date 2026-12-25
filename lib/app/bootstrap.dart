import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/my_app.dart';
import 'package:podvidious/app/presentation/modules/splash/views/splash_view.dart';

/// Enseña la pantalla de arranque mientras [initialize] prepara la app.
class Bootstrap extends StatefulWidget {
  const Bootstrap({
    super.key,
    required this.initialize,
    this.minimum = Duration.zero,
    this.visible,
  });

  final Future<ProviderContainer> Function() initialize;

  /// Lo menos que se ve la pantalla de arranque, para que no sea un destello.
  final Duration minimum;

  /// Cuándo se ve de verdad: desde ahí cuenta [minimum].
  final Future<void>? visible;

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late final Future<ProviderContainer> _container = _start();

  /// La app se prepara mientras pasa el tiempo mínimo, no después.
  Future<ProviderContainer> _start() async {
    final shown = widget.visible ?? Future<void>.value();
    final held = shown.then((_) => Future<void>.delayed(widget.minimum));
    final container = await widget.initialize();
    await held;
    return container;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ProviderContainer>(
      future: _container,
      builder: (context, snapshot) {
        final container = snapshot.data;
        if (container == null) {
          return Directionality(
            textDirection: TextDirection.ltr,
            child: SplashView(error: snapshot.error),
          );
        }
        // El contenedor es del proceso, no de la interfaz: lo que no dependa
        // de una pantalla (audio, cola) se lee desde él.
        return UncontrolledProviderScope(
          container: container,
          child: TranslationProvider(child: const MyApp()),
        );
      },
    );
  }
}
