import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/services/instance_url.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podvidious/app/presentation/modules/setup/controller/state/setup_state.dart';

final setupControllerProvider =
    NotifierProvider.autoDispose<SetupController, SetupState>(
      SetupController.new,
    );

class SetupController extends Notifier<SetupState> {
  @override
  SetupState build() => const SetupState();

  /// Prueba la dirección y, si responde, la guarda.
  Future<bool> submit(String input) async {
    final url = normalizeInstanceUrl(input);
    if (url == null) {
      state = const SetupState(
        failure: Failure(FailureCode.invalidInstanceUrl),
      );
      return false;
    }

    state = const SetupState(checking: true);
    final result = await ref.read(instanceRepositoryProvider).check(url);
    if (!ref.mounted) return false;

    switch (result) {
      case Left(value: final failure):
        state = SetupState(failure: failure);
        return false;
      case Right():
        await ref.read(settingsControllerProvider.notifier).setInstanceUrl(url);
        return true;
    }
  }
}
