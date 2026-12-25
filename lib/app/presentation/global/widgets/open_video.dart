import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/video.dart';
import 'package:podvidious/app/application/models/video_availability.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/controllers/queue/queue_controller.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podvidious/app/presentation/global/utils/failure_message.dart';
import 'package:podvidious/app/presentation/routes/app_tab.dart';

/// Qué pasa al pulsar un vídeo.
void openVideo(BuildContext context, Video video) {
  if (!video.needsCheck) {
    _showOptions(context, video);
    return;
  }
  showDialog<void>(
    context: context,
    builder: (_) => _UnavailableDialog(
      video,
      onAvailable: () => _showOptions(context, video),
    ),
  );
}

void _showOptions(BuildContext context, Video video) {
  final messenger = ScaffoldMessenger.of(context);
  // Se leen aquí: la hoja se pinta fuera de la pestaña.
  final router = GoRouter.of(context);
  final location = GoRouterState.of(context).uri;
  final tab = AppTab.of(location);
  // No se ofrece visitar el canal en el que ya se está.
  final canVisit =
      video.authorId.isNotEmpty &&
      !location.path.endsWith('/channel/${video.authorId}');
  showModalBottomSheet<void>(
    context: context,
    // Por encima de la barra de pestañas y el minirreproductor.
    useRootNavigator: true,
    showDragHandle: true,
    builder: (_) => _VideoOptions(
      video,
      messenger: messenger,
      onVisitChannel: canVisit
          ? () => router.push(tab.channelPath(video.authorId, video.author))
          : null,
    ),
  );
}

/// Qué hacer con un vídeo que se puede escuchar.
class _VideoOptions extends ConsumerWidget {
  const _VideoOptions(
    this.video, {
    required this.messenger,
    required this.onVisitChannel,
  });

  final Video video;

  /// El de la pantalla, para avisar cuando la hoja ya se ha cerrado.
  final ScaffoldMessengerState messenger;
  final VoidCallback? onVisitChannel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              video.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.play_arrow),
            title: Text(t.global.play),
            onTap: () {
              ref.read(queueControllerProvider.notifier).playNow(video);
              Navigator.of(context).pop();
            },
          ),
          ListTile(
            leading: const Icon(Icons.playlist_add),
            title: Text(t.global.addToQueue),
            onTap: () async {
              final queue = ref.read(queueControllerProvider.notifier);
              Navigator.of(context).pop();
              final added = await queue.add(video);
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    added ? t.global.added : t.global.alreadyQueued,
                  ),
                ),
              );
            },
          ),
          if (onVisitChannel case final VoidCallback visit)
            ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: Text(t.global.visitChannel),
              onTap: () {
                Navigator.of(context).pop();
                visit();
              },
            ),
        ],
      ),
    );
  }
}

/// Explica por qué un vídeo no se puede escuchar todavía. Si al consultar su
/// ficha resulta que sí se puede, se cierra y sigue como cualquier otro.
class _UnavailableDialog extends HookConsumerWidget {
  const _UnavailableDialog(this.video, {required this.onAvailable});

  final Video video;
  final VoidCallback onAvailable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;

    // Las listas no siempre dicen el motivo: entonces se consulta la ficha.
    final request = useMemoized(() async {
      if (video.live) {
        return Either<Failure, VideoAvailability>.right(VideoAvailability.live);
      }
      if (video.upcoming) {
        return Either<Failure, VideoAvailability>.right(
          VideoAvailability.upcoming,
        );
      }
      final url = ref.read(settingsControllerProvider).instanceUrl!;
      return ref.read(videoRepositoryProvider).availability(url, video.id);
    });
    final result = useFuture(request).data;
    final available =
        result != null &&
        result is Right<Failure, VideoAvailability> &&
        result.value == VideoAvailability.available;

    useEffect(() {
      if (!available) return null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        Navigator.of(context).pop();
        onAvailable();
      });
      return null;
    }, [available]);

    final reason = switch (result) {
      null => null,
      Left(value: final failure) => failureMessage(t, failure),
      Right(value: final availability) => switch (availability) {
        VideoAvailability.live => t.global.reasonLive,
        VideoAvailability.upcoming => t.global.reasonUpcoming,
        VideoAvailability.processing => t.global.reasonProcessing,
        VideoAvailability.membersOnly => t.global.reasonMembers,
        VideoAvailability.available => null,
      },
    };

    // Mientras se consulta no se sabe todavía si habrá algo que explicar.
    if (reason == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // En los de miembros no vale decir «todavía».
    final members =
        result is Right<Failure, VideoAvailability> &&
        result.value == VideoAvailability.membersOnly;

    return AlertDialog(
      title: Text(members ? t.global.membersTitle : t.global.unavailableTitle),
      content: Text(reason),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.global.gotIt),
        ),
      ],
    );
  }
}
