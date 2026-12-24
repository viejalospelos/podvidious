import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:podtube/app/presentation/global/text/texts.dart';
import 'package:podtube/app/presentation/routes/app_tab.dart';

/// Pantalla principal de una pestaña: título y buscador.
class TabScaffold extends StatelessWidget {
  const TabScaffold({super.key, required this.tab, required this.body});

  final AppTab tab;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tab.title),
        actions: [
          IconButton(
            tooltip: searchTitle,
            icon: const Icon(Icons.search),
            onPressed: () => context.go(tab.searchPath),
          ),
        ],
      ),
      body: body,
    );
  }
}
