import 'package:podvidious/app/generated/translations.g.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/application/models/audio_quality.dart';
import 'package:podvidious/app/application/models/audio_variant.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';

class AudioCard extends ConsumerWidget {
  const AudioCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final titles = Theme.of(context).textTheme.titleMedium;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(t.settings.audioQuality, style: titles),
            SegmentedButton<AudioQuality>(
              segments: [
                ButtonSegment(
                  value: AudioQuality.low,
                  label: Text(t.settings.qualityLow),
                ),
                ButtonSegment(
                  value: AudioQuality.medium,
                  label: Text(t.settings.qualityMedium),
                ),
                ButtonSegment(
                  value: AudioQuality.high,
                  label: Text(t.settings.qualityHigh),
                ),
              ],
              selected: {settings.quality},
              onSelectionChanged: (value) => controller.setQuality(value.first),
            ),
            Text(
              t.settings.qualityHelp,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(t.settings.volume, style: titles),
            SegmentedButton<AudioVariant>(
              segments: [
                ButtonSegment(
                  value: AudioVariant.original,
                  label: Text(t.settings.volumeOriginal),
                ),
                ButtonSegment(
                  value: AudioVariant.leveled,
                  label: Text(t.settings.volumeLeveled),
                ),
              ],
              selected: {settings.variant},
              onSelectionChanged: (value) => controller.setVariant(value.first),
            ),
            Text(
              t.settings.volumeHelp,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
