import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/controllers/queue/queue_controller.dart';
import 'package:podvidious/app/presentation/global/controllers/session/session_controller.dart';
import 'package:podvidious/app/presentation/global/widgets/tab_scaffold.dart';
import 'package:podvidious/app/presentation/modules/queue/views/widgets/queue_tile.dart';
import 'package:podvidious/app/presentation/modules/queue/views/widgets/save_playlist_dialog.dart';
import 'package:podvidious/app/presentation/routes/app_tab.dart';

class QueueView extends HookConsumerWidget {
  const QueueView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final state = ref.watch(queueControllerProvider);
    final controller = ref.read(queueControllerProvider.notifier);
    final current = useStream(
      ref.watch(audioHandlerProvider).mediaItem,
    ).data?.id;
    final items = state.items;

    Future<void> confirmClear() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(t.queue.clearTitle),
          content: Text(t.queue.clearBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(false),
              child: Text(t.global.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialog).pop(true),
              child: Text(t.queue.confirmClear),
            ),
          ],
        ),
      );
      if (confirmed ?? false) await controller.clear();
    }

    return TabScaffold(
      tab: AppTab.queue,
      actions: [
        // Las listas son de la cuenta: sin sesión no hay dónde guardar.
        if (items.isNotEmpty && ref.watch(hasSessionProvider))
          IconButton(
            tooltip: t.queue.saveAsPlaylist,
            icon: const Icon(Icons.save_outlined),
            onPressed: () => saveQueueAsPlaylist(context, [
              for (final item in items) item.id,
            ]),
          ),
        if (items.isNotEmpty)
          IconButton(
            tooltip: t.queue.clear,
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: confirmClear,
          ),
      ],
      body: items.isEmpty
          ? Center(child: Text(t.queue.empty))
          : ReorderableListView.builder(
              buildDefaultDragHandles: false,
              itemCount: items.length,
              onReorder: (from, to) =>
                  // `to` cuenta aún con el elemento en su sitio antiguo.
                  controller.move(from, to > from ? to - 1 : to),
              itemBuilder: (context, index) {
                final item = items[index];

                return Dismissible(
                  key: ValueKey(item.id),
                  background: ColoredBox(
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: const Center(child: Icon(Icons.delete_outline)),
                  ),
                  onDismissed: (_) => controller.remove(item.id),
                  child: QueueTile(
                    item,
                    index: index,
                    playing: item.id == current,
                    downloading: state.downloading.containsKey(item.id),
                    progress: state.downloading[item.id],
                    noAudio: state.noAudio.contains(item.id),
                    onTap: () => controller.playItem(item.id),
                  ),
                );
              },
            ),
    );
  }
}
