import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/utils/failure_message.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/presentation/global/controllers/session/session_controller.dart';

class SessionCard extends ConsumerWidget {
  const SessionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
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
            Text(t.settings.session, style: theme.textTheme.titleMedium),
            Text(
              session == null
                  ? t.settings.loginHelp
                  : t.settings.loggedIn(username: session.username),
            ),
            if (state.failure != null)
              Text(
                failureMessage(t, state.failure!),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            if (state.busy) const LinearProgressIndicator(),
            session == null
                ? FilledButton(
                    onPressed: state.busy ? null : controller.login,
                    child: Text(t.settings.login),
                  )
                : OutlinedButton(
                    onPressed: state.busy ? null : controller.logout,
                    child: Text(t.settings.logout),
                  ),
          ],
        ),
      ),
    );
  }
}
