import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/my_app.dart';
import 'package:podvidious/app/presentation/modules/splash/views/splash_view.dart';

/// Enseña la pantalla de arranque mientras [initialize] prepara la app.
class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key, required this.initialize});

  final Future<ProviderContainer> Function() initialize;

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late final Future<ProviderContainer> _container = widget.initialize();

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
