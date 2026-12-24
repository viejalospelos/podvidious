import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podtube/app/presentation/modules/prototype/controller/prototype_controller.dart';
import 'package:podtube/app/presentation/modules/prototype/text/texts.dart';

/// Versión de yt-dlp y su actualización.
class EngineCard extends ConsumerWidget {
  const EngineCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(prototypeControllerProvider);
    final controller = ref.read(prototypeControllerProvider.notifier);
    final versions = state.versions;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              versions == null
                  ? state.engineError ?? loadingEngineMsg
                  : 'yt-dlp ${versions.active} (APK: ${versions.bundled})'
                        '${versions.pending == null ? '' : '\nPendiente: ${versions.pending}'}',
            ),
            if (state.updating) const LinearProgressIndicator(),
            Row(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: state.updating || versions == null
                      ? null
                      : () async {
                          final message = await controller.update();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(message)));
                        },
                  child: const Text(updateLabel),
                ),
                if (versions?.pending != null)
                  FilledButton(
                    onPressed: controller.restart,
                    child: const Text(restartLabel),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
