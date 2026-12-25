import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/application/models/channel.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/controllers/session/session_controller.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podvidious/app/presentation/global/utils/failure_message.dart';
import 'package:podvidious/app/presentation/modules/channels/controller/channels_controller.dart';
import 'package:podvidious/app/presentation/modules/channels/views/widgets/channel_avatar.dart';
import 'package:podvidious/app/presentation/modules/feed/controller/feed_controller.dart';

/// Avatar del canal y el botón para suscribirse o darse de baja. Sin sesión no
/// hay suscripciones y no se enseña.
class SubscriptionHeader extends HookConsumerWidget {
  const SubscriptionHeader(this.channel, {super.key});

  final Channel channel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(hasSessionProvider)) return const SizedBox.shrink();

    final t = context.t;
    final subscriptions = ref.watch(channelsControllerProvider);
    final busy = useState(false);

    final subscribed = subscriptions.channels.any((c) => c.id == channel.id);
    // Hasta tener las suscripciones no se sabe qué botón toca.
    final known =
        subscribed || (!subscriptions.loading && subscriptions.failure == null);

    Future<void> change() async {
      if (subscribed) {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            title: Text(t.channels.unsubscribeTitle(name: channel.name)),
            content: Text(t.channels.unsubscribeBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialog).pop(false),
                child: Text(t.global.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialog).pop(true),
                child: Text(t.channels.unsubscribe),
              ),
            ],
          ),
        );
        if (!(confirmed ?? false) || !context.mounted) return;
      }
      final url = ref.read(settingsControllerProvider).instanceUrl;
      final session = ref.read(sessionControllerProvider).session;
      if (url == null || session == null) return;

      busy.value = true;
      final repository = ref.read(channelRepositoryProvider);
      final result = subscribed
          ? await repository.unsubscribe(url, session, channel.id)
          : await repository.subscribe(url, session, channel.id);
      if (!context.mounted) return;

      if (result case Left(value: final failure)) {
        busy.value = false;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failureMessage(t, failure))));
        return;
      }
      // Canales y Novedades dependen de las suscripciones.
      ref.invalidate(feedControllerProvider);
      await ref.read(channelsControllerProvider.notifier).load();
      if (context.mounted) busy.value = false;
    }

    final onPressed = busy.value ? null : change;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Row(
        children: [
          ChannelAvatar(channel),
          const Spacer(),
          if (busy.value)
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          if (known)
            subscribed
                ? OutlinedButton(
                    onPressed: onPressed,
                    child: Text(t.channels.unsubscribe),
                  )
                : FilledButton(
                    onPressed: onPressed,
                    child: Text(t.channels.subscribe),
                  ),
        ],
      ),
    );
  }
}
