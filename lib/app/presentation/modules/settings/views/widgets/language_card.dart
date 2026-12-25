import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';

/// Nombre de cada idioma, escrito en ese idioma. Sale de sus traducciones: para
/// añadir uno basta con crear sus archivos `*.i18n.json`.
final _languages = {
  for (final locale in AppLocale.values)
    locale.languageCode: locale.buildSync().global.languageName,
};

/// Valor de la opción «Automático», que sigue el idioma del móvil.
const _automatic = '';

/// Fila con el idioma actual; al pulsarla se elige en una hoja inferior.
class LanguageCard extends ConsumerWidget {
  const LanguageCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final saved = ref.watch(
      settingsControllerProvider.select((settings) => settings.languageCode),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        title: Text(t.settings.language),
        subtitle: Text(_languages[saved] ?? t.settings.languageAuto),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          // Por encima de la barra de pestañas y el minirreproductor.
          useRootNavigator: true,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          // Un código sin traducciones (o uno antiguo) cuenta como automático.
          builder: (_) => _LanguageSheet(
            _languages.containsKey(saved) ? saved! : _automatic,
          ),
        ),
      ),
    );
  }
}

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet(this.current);

  final String current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;

    Widget option(String code, String name) =>
        RadioListTile<String>(value: code, title: Text(name));

    return SafeArea(
      child: RadioGroup<String>(
        groupValue: current,
        onChanged: (code) {
          ref
              .read(settingsControllerProvider.notifier)
              .setLanguage(code == _automatic ? null : code);
          Navigator.of(context).pop();
        },
        // Se ajusta al contenido y se desplaza cuando no cabe.
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                t.settings.language,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            option(_automatic, t.settings.languageAuto),
            for (final MapEntry(:key, :value) in _languages.entries)
              option(key, value),
          ],
        ),
      ),
    );
  }
}
