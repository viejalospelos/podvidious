import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/application/services/save_as_playlist.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/controllers/session/session_controller.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podvidious/app/presentation/global/utils/failure_message.dart';
import 'package:podvidious/app/presentation/modules/playlists/controller/playlists_controller.dart';

/// Pide un nombre, guarda la cola como lista y avisa del resultado.
Future<void> saveQueueAsPlaylist(
  BuildContext context,
  List<String> videoIds,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = await showDialog<String>(
    context: context,
    // Guardando no se puede cerrar tocando fuera.
    barrierDismissible: false,
    builder: (_) => _SavePlaylistDialog(videoIds),
  );
  if (message != null) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SavePlaylistDialog extends HookConsumerWidget {
  const _SavePlaylistDialog(this.videoIds);

  final List<String> videoIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    // Un nombre ya puesto, con la fecha y la hora, y seleccionado entero: se
    // acepta tal cual o se escribe otro encima.
    final initial = useMemoized(() {
      final date = DateFormat('yyMMdd_HHmmss').format(DateTime.now());
      final text = t.queue.defaultName(date: date);
      return TextEditingValue(
        text: text,
        selection: TextSelection(baseOffset: 0, extentOffset: text.length),
      );
    });
    final name = useTextEditingController.fromValue(initial);
    useListenable(name);
    // Cuántos van; `null` mientras se escribe el nombre.
    final done = useState<int?>(null);
    final title = name.text.trim();

    Future<void> save() async {
      final url = ref.read(settingsControllerProvider).instanceUrl;
      final session = ref.read(sessionControllerProvider).session;
      if (title.isEmpty || url == null || session == null) return;

      done.value = 0;
      final result = await saveAsPlaylist(
        ref.read(playlistRepositoryProvider),
        url,
        session,
        title: title,
        videoIds: videoIds,
        onProgress: (count) {
          if (context.mounted) done.value = count;
        },
      );
      if (!context.mounted) return;

      final message = switch (result) {
        Left(value: final failure) => failureMessage(t, failure),
        Right(value: 0) => t.queue.saved(name: title),
        Right(value: final failed) => t.queue.savedPartially(
          n: failed,
          name: title,
        ),
      };
      ref.invalidate(playlistsControllerProvider);
      Navigator.of(context).pop(message);
    }

    final progress = done.value;

    return PopScope(
      canPop: progress == null,
      child: AlertDialog(
        title: Text(t.queue.saveAsPlaylist),
        content: progress == null
            ? TextField(
                controller: name,
                autofocus: true,
                maxLength: 100,
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => save(),
                decoration: InputDecoration(labelText: t.queue.playlistName),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  Text(t.queue.saving(done: progress, total: videoIds.length)),
                  LinearProgressIndicator(value: progress / videoIds.length),
                ],
              ),
        actions: progress != null
            ? null
            : [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(t.global.cancel),
                ),
                FilledButton(
                  onPressed: title.isEmpty ? null : save,
                  child: Text(t.queue.save),
                ),
              ],
      ),
    );
  }
}
