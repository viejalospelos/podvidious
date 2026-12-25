import 'package:flutter/material.dart';

/// Contenido centrado que se puede deslizar, para que «deslizar para actualizar»
/// funcione también cuando no hay lista (cargando, fallo o vacía).
class CenteredScrollable extends StatelessWidget {
  const CenteredScrollable({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    physics: const AlwaysScrollableScrollPhysics(),
    slivers: [
      SliverFillRemaining(hasScrollBody: false, child: Center(child: child)),
    ],
  );
}
