import 'package:podvidious/app/generated/translations.g.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:podvidious/app/presentation/routes/app_tab.dart';

/// Pantalla principal de una pestaña: título y buscador.
class TabScaffold extends StatelessWidget {
  const TabScaffold({
    super.key,
    required this.tab,
    required this.body,
    this.actions = const [],
  });

  final AppTab tab;
  final Widget body;

  /// A la izquierda del buscador.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(
        title: Text(tab.title(t)),
        actions: [
          ...actions,
          IconButton(
            tooltip: t.global.search,
            icon: const Icon(Icons.search),
            onPressed: () => context.go(tab.searchPath),
          ),
        ],
      ),
      body: body,
    );
  }
}
