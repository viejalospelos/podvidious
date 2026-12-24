import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podtube/app/providers.dart';
import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/presentation/modules/settings/controller/state/engine_state.dart';
import 'package:podtube/app/presentation/modules/settings/text/texts.dart';

final engineControllerProvider =
    NotifierProvider<EngineController, EngineState>(EngineController.new);

/// Versión de yt-dlp y su actualización.
class EngineController extends Notifier<EngineState> {
  @override
  EngineState build() {
    Future.microtask(loadVersions);
    return const EngineState();
  }

  Future<void> loadVersions() async {
    switch (await ref.read(downloadEngineProvider).versions()) {
      case Left(value: final failure):
        state = state.copyWith(error: failure.message);
      case Right(value: final versions):
        state = state.copyWith(versions: versions, error: null);
    }
  }

  Future<String> update() async {
    state = state.copyWith(updating: true);
    final result = await ref.read(downloadEngineProvider).update();
    state = state.copyWith(updating: false);
    await loadVersions();

    return switch (result) {
      Left(value: final failure) => failure.message,
      Right(value: (updated: true, :final version)) => updatedMsg(version),
      Right() => upToDateMsg,
    };
  }

  Future<void> restart() => ref.read(downloadEngineProvider).restart();
}
