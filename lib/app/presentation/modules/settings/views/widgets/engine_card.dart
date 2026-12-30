import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/utils/failure_message.dart';
import 'package:podvidious/app/presentation/modules/settings/controller/engine_controller.dart';

/// Versión de yt-dlp y su actualización.
class EngineCard extends ConsumerWidget {
  const EngineCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final state = ref.watch(engineControllerProvider);
    final controller = ref.read(engineControllerProvider.notifier);
    final versions = state.versions;
    final pending = versions?.pending;

    // La actualización baja código y la app lo ejecuta: se dice y se pide
    // permiso antes (lo exige F-Droid).
    Future<void> update() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(t.settings.updateTitle),
          content: Text(t.settings.updateBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(false),
              child: Text(t.global.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialog).pop(true),
              child: Text(t.settings.download),
            ),
          ],
        ),
      );
      if (!(confirmed ?? false)) return;

      final result = await controller.update();
      if (!context.mounted) return;
      final message = switch (result) {
        Left(value: final failure) => failureMessage(t, failure),
        Right(value: (updated: true, :final version)) => t.settings.updated(
          version: version,
        ),
        Right() => t.settings.upToDate,
      };
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            if (versions != null) ...[
              Text('yt-dlp ${versions.active} (APK: ${versions.bundled})'),
              if (pending != null) Text(t.settings.pending(version: pending)),
            ] else if (state.failure != null)
              Text(failureMessage(t, state.failure!))
            else
              Text(t.settings.startingPython),
            if (state.updating) const LinearProgressIndicator(),
            Row(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: state.updating || versions == null ? null : update,
                  child: Text(t.settings.update),
                ),
                if (pending != null)
                  FilledButton(
                    onPressed: controller.restart,
                    child: Text(t.settings.restart),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
