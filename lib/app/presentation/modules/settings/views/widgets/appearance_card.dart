import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/application/models/appearance.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';

/// Claro u oscuro, y el color del que sale el tema.
class AppearanceCard extends ConsumerWidget {
  const AppearanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text(
                  t.settings.appearance,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SegmentedButton<AppThemeMode>(
                  // A todo el ancho, sin la marca de elegido y con poco margen:
                  // así «Automática» cabe en una línea.
                  expandedInsets: EdgeInsets.zero,
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  segments: [
                    ButtonSegment(
                      value: AppThemeMode.system,
                      label: Text(t.settings.themeSystem),
                    ),
                    ButtonSegment(
                      value: AppThemeMode.dark,
                      label: Text(t.settings.themeDark),
                    ),
                    ButtonSegment(
                      value: AppThemeMode.light,
                      label: Text(t.settings.themeLight),
                    ),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (value) =>
                      controller.setThemeMode(value.first),
                ),
              ],
            ),
          ),
          ListTile(
            title: Text(t.settings.seedColor),
            trailing: CircleAvatar(
              radius: 14,
              backgroundColor: Color(settings.seedColor),
            ),
            onTap: () => showModalBottomSheet<void>(
              context: context,
              // Por encima de la barra de pestañas y el minirreproductor.
              useRootNavigator: true,
              isScrollControlled: true,
              useSafeArea: true,
              showDragHandle: true,
              builder: (_) => const _ColorSheet(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rejilla de colores; se desplaza si no cabe.
class _ColorSheet extends ConsumerWidget {
  const _ColorSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final current = ref.watch(
      settingsControllerProvider.select((settings) => settings.seedColor),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text(
              t.settings.seedColor,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 20,
              runSpacing: 16,
              children: [
                for (final color in seedColors)
                  InkWell(
                    key: ValueKey(color),
                    customBorder: const CircleBorder(),
                    onTap: () {
                      ref
                          .read(settingsControllerProvider.notifier)
                          .setSeedColor(color);
                      Navigator.of(context).pop();
                    },
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(color),
                      child: color == current
                          ? Icon(
                              Icons.check,
                              size: 28,
                              // Que se vea sobre tonos claros y oscuros.
                              color:
                                  ThemeData.estimateBrightnessForColor(
                                        Color(color),
                                      ) ==
                                      Brightness.dark
                                  ? Colors.white
                                  : Colors.black87,
                            )
                          : null,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
