import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podtube/app/presentation/global/controllers/session/session_controller.dart';
import 'package:podtube/app/presentation/modules/settings/text/texts.dart';

class SessionCard extends ConsumerWidget {
  const SessionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sessionControllerProvider);
    final controller = ref.read(sessionControllerProvider.notifier);
    final theme = Theme.of(context);
    final session = state.session;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(sessionTitle, style: theme.textTheme.titleMedium),
            Text(session == null ? loginHelp : loggedInMsg(session.username)),
            if (state.message != null)
              Text(
                state.message!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            if (state.busy) const LinearProgressIndicator(),
            session == null
                ? FilledButton(
                    onPressed: state.busy ? null : controller.login,
                    child: const Text(loginLabel),
                  )
                : OutlinedButton(
                    onPressed: state.busy ? null : controller.logout,
                    child: const Text(logoutLabel),
                  ),
          ],
        ),
      ),
    );
  }
}
