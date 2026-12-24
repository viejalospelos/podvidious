import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/application/models/audio_quality.dart';
import 'package:podtube/app/application/models/download_task.dart';
import 'package:podtube/app/application/models/episode.dart';
import 'package:podtube/app/presentation/global/widgets/mini_player.dart';
import 'package:podtube/app/presentation/modules/prototype/controller/prototype_controller.dart';
import 'package:podtube/app/presentation/modules/prototype/text/texts.dart';
import 'package:podtube/app/presentation/modules/prototype/views/widgets/engine_card.dart';

class PrototypeView extends HookConsumerWidget {
  const PrototypeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final urlController = useTextEditingController();
    final state = ref.watch(prototypeControllerProvider);
    final controller = ref.read(prototypeControllerProvider.notifier);
    final titles = Theme.of(context).textTheme.titleMedium;

    Future<void> submit({required bool playWhenDone}) async {
      final result = await controller.download(
        urlController.text,
        playWhenDone: playWhenDone,
      );
      if (!context.mounted) return;
      switch (result) {
        case Left(value: final failure):
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(failure.message)));
        case Right():
          urlController.clear();
          FocusScope.of(context).unfocus();
      }
    }

    final pending = state.tasks.values
        .where((task) => task.status != DownloadStatus.done)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Podtube')),
      bottomNavigationBar: const MiniPlayer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: urlController,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              labelText: urlLabel,
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: pasteTooltip,
                icon: const Icon(Icons.content_paste),
                onPressed: () async {
                  final data = await Clipboard.getData(Clipboard.kTextPlain);
                  urlController.text = data?.text ?? '';
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          SegmentedButton<AudioQuality>(
            segments: const [
              ButtonSegment(value: AudioQuality.high, label: Text(qualityHigh)),
              ButtonSegment(
                value: AudioQuality.medium,
                label: Text(qualityMedium),
              ),
              ButtonSegment(value: AudioQuality.low, label: Text(qualityLow)),
            ],
            selected: {state.quality},
            onSelectionChanged: (value) => controller.setQuality(value.first),
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => submit(playWhenDone: true),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text(listenLabel),
                ),
              ),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => submit(playWhenDone: false),
                  icon: const Icon(Icons.download),
                  label: const Text(downloadOnlyLabel),
                ),
              ),
            ],
          ),
          if (pending.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(downloadsTitle, style: titles),
            for (final task in pending) _TaskTile(task),
          ],
          const SizedBox(height: 24),
          Text(episodesTitle, style: titles),
          if (state.episodes.isEmpty)
            const ListTile(title: Text(noEpisodesMsg)),
          for (final episode in state.episodes)
            _EpisodeTile(episode, onTap: () => controller.play(episode)),
          const SizedBox(height: 24),
          const EngineCard(),
        ],
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile(this.task);

  final DownloadTask task;

  @override
  Widget build(BuildContext context) {
    final failed = task.status == DownloadStatus.error;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        task.title ?? task.url,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: switch (task.status) {
        DownloadStatus.queued => const Text(queuedMsg),
        DownloadStatus.error => SelectableText(
          task.error ?? '',
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        _ => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(
              task.progress == null
                  ? preparingMsg
                  : '${(task.progress! * 100).round()} %',
            ),
            LinearProgressIndicator(value: task.progress),
          ],
        ),
      },
      leading: Icon(failed ? Icons.error_outline : Icons.downloading),
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile(this.episode, {required this.onTap});

  final Episode episode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final megabytes = (episode.size / (1024 * 1024)).toStringAsFixed(1);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.headphones),
      title: Text(episode.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${episode.author}\n'
        '${episode.ext} · ${episode.codec} · ${episode.bitrate} kbps · $megabytes MB\n'
        'Arranque ${episode.startupSeconds} s · total ${episode.totalSeconds} s',
      ),
      isThreeLine: true,
      onTap: onTap,
    );
  }
}
