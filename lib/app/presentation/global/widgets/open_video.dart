import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:podtube/app/providers.dart';
import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/core/failure/failure.dart';
import 'package:podtube/app/application/models/video.dart';
import 'package:podtube/app/application/models/video_availability.dart';
import 'package:podtube/app/generated/translations.g.dart';
import 'package:podtube/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podtube/app/presentation/global/utils/failure_message.dart';

/// Qué pasa al pulsar un vídeo.
void openVideo(BuildContext context, Video video) {
  if (!video.needsCheck) {
    _play(context);
    return;
  }
  showDialog<void>(
    context: context,
    builder: (_) =>
        _UnavailableDialog(video, onAvailable: () => _play(context)),
  );
}

void _play(BuildContext context) {
  // Reproducir y encolar llegan en el paso 8.
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(context.t.global.comingSoon)));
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
