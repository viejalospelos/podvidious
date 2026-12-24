import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podtube/app/application/models/audio_quality.dart';
import 'package:podtube/app/application/models/audio_variant.dart';
import 'package:podtube/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podtube/app/presentation/modules/settings/text/texts.dart';

class AudioCard extends ConsumerWidget {
  const AudioCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            Text(qualityTitle, style: titles),
            SegmentedButton<AudioQuality>(
              segments: const [
                ButtonSegment(
                  value: AudioQuality.high,
                  label: Text(qualityHigh),
                ),
                ButtonSegment(
                  value: AudioQuality.medium,
                  label: Text(qualityMedium),
                ),
                ButtonSegment(value: AudioQuality.low, label: Text(qualityLow)),
              ],
              selected: {settings.quality},
              onSelectionChanged: (value) => controller.setQuality(value.first),
            ),
            const SizedBox(height: 8),
            Text(variantTitle, style: titles),
            SegmentedButton<AudioVariant>(
              segments: const [
                ButtonSegment(
                  value: AudioVariant.original,
                  label: Text(variantOriginal),
                ),
                ButtonSegment(
                  value: AudioVariant.leveled,
                  label: Text(variantLeveled),
                ),
              ],
              selected: {settings.variant},
              onSelectionChanged: (value) => controller.setVariant(value.first),
            ),
            Text(variantHelp, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
