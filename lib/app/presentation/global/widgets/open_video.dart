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
  if (video.playable) {
    // Reproducir y encolar llegan en el paso 8.
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.t.global.comingSoon)));
    return;
  }
  showDialog<void>(context: context, builder: (_) => _UnavailableDialog(video));
}

/// Explica por qué un vídeo no se puede escuchar todavía.
class _UnavailableDialog extends HookConsumerWidget {
  const _UnavailableDialog(this.video);

  final Video video;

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

    final reason = switch (result) {
      null => null,
      Left(value: final failure) => failureMessage(t, failure),
      Right(value: final availability) => switch (availability) {
        VideoAvailability.live => t.global.reasonLive,
        VideoAvailability.upcoming => t.global.reasonUpcoming,
        VideoAvailability.processing => t.global.reasonProcessing,
        // La lista estaba desfasada.
        VideoAvailability.available => t.global.comingSoon,
      },
    };

    return AlertDialog(
      title: Text(t.global.unavailableTitle),
      content: reason == null ? const LinearProgressIndicator() : Text(reason),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.global.gotIt),
        ),
      ],
    );
  }
}
