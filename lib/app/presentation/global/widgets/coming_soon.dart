import 'package:podtube/app/generated/translations.g.dart';
import 'package:flutter/material.dart';

/// Marcador de las pantallas que aún no tienen contenido.
class ComingSoon extends StatelessWidget {
  const ComingSoon({super.key});

  @override
  Widget build(BuildContext context) =>
      Center(child: Text(context.t.global.comingSoon));
}
