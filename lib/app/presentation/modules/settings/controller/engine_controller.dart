import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/presentation/modules/settings/controller/state/engine_state.dart';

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
        state = state.copyWith(failure: failure);
      case Right(value: final versions):
        state = state.copyWith(versions: versions, failure: null);
    }
  }

  Future<Either<Failure, ({bool updated, String version})>> update() async {
    state = state.copyWith(updating: true);
    final result = await ref.read(downloadEngineProvider).update();
    state = state.copyWith(updating: false);
    await loadVersions();
    return result;
  }

  Future<void> restart() => ref.read(downloadEngineProvider).restart();
}
