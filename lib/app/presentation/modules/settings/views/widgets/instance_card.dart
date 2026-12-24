import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podtube/app/providers.dart';
import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podtube/app/presentation/modules/settings/text/texts.dart';
import 'package:podtube/app/presentation/routes/app_router.dart';

class InstanceCard extends ConsumerWidget {
  const InstanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = ref.watch(
      settingsControllerProvider.select((settings) => settings.instanceUrl),
    );

    Future<void> test() async {
      final result = await ref.read(instanceRepositoryProvider).check(url!);
      if (!context.mounted) return;
      final message = switch (result) {
        Left(value: final failure) => failure.message,
        Right(value: final version) => connectedMsg(version),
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
            Text(instanceTitle, style: Theme.of(context).textTheme.titleMedium),
            Text(url ?? ''),
            Row(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: url == null ? null : test,
                  child: const Text(testLabel),
                ),
                TextButton(
                  onPressed: () => context.push(setupPath),
                  child: const Text(changeLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
