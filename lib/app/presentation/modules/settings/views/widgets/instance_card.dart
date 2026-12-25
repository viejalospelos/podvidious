import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/utils/failure_message.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podvidious/app/presentation/routes/app_router.dart';

class InstanceCard extends ConsumerWidget {
  const InstanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final url = ref.watch(
      settingsControllerProvider.select((settings) => settings.instanceUrl),
    );

    Future<void> test() async {
      final result = await ref.read(instanceRepositoryProvider).check(url!);
      if (!context.mounted) return;
      final message = switch (result) {
        Left(value: final failure) => failureMessage(t, failure),
        Right(value: final version) => t.settings.connected(version: version),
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
            Text(
              t.settings.instance,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(url ?? ''),
            Row(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: url == null ? null : test,
                  child: Text(t.settings.test),
                ),
                TextButton(
                  onPressed: () => context.push(setupPath),
                  child: Text(t.settings.change),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
