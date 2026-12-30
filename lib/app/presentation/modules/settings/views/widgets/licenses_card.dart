import 'package:flutter/material.dart';
import 'package:podvidious/app/generated/translations.g.dart';

/// Fila que abre las licencias de todo lo que lleva la app.
class LicensesCard extends StatelessWidget {
  const LicensesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        title: Text(t.settings.licenses),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => showLicensePage(
          context: context,
          applicationName: 'Podvidious',
          applicationLegalese:
              'GPL-3.0-or-later\nhttps://github.com/viejalospelos/podvidious',
        ),
      ),
    );
  }
}
