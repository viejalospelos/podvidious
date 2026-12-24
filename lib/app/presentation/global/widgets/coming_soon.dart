import 'package:flutter/material.dart';
import 'package:podtube/app/presentation/global/text/texts.dart';

/// Marcador de las pantallas que aún no tienen contenido.
class ComingSoon extends StatelessWidget {
  const ComingSoon({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text(comingSoonMsg));
}
