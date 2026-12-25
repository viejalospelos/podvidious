import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/presentation/global/controllers/session/session_controller.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podvidious/app/presentation/modules/channels/controller/state/channels_state.dart';

final channelsControllerProvider =
    NotifierProvider<ChannelsController, ChannelsState>(ChannelsController.new);

/// Se guardan mientras la app está abierta: cada uno cuesta una petición.
final channelAvatarProvider = FutureProvider.family<String?, String>((
  ref,
  channelId,
) async {
  final url = ref.watch(
    settingsControllerProvider.select((settings) => settings.instanceUrl),
  );
  if (url == null) return null;
  return ref.watch(channelRepositoryProvider).avatar(url, channelId);
});

class ChannelsController extends Notifier<ChannelsState> {
  /// Para descartar respuestas de una sesión o instancia anterior.
  int _request = 0;

  @override
  ChannelsState build() {
    // Al cambiar de cuenta o de instancia se vuelve a pedir.
    ref.watch(sessionControllerProvider.select((s) => s.session?.token));
    ref.watch(settingsControllerProvider.select((s) => s.instanceUrl));
    Future.microtask(load);
    return const ChannelsState();
  }

  Future<void> load() async {
    final url = ref.read(settingsControllerProvider).instanceUrl;
    final session = ref.read(sessionControllerProvider).session;
    final request = ++_request;
    if (url == null || session == null) return;

    state = state.copyWith(loading: true, failure: null);
    final result = await ref
        .read(channelRepositoryProvider)
        .subscriptions(url, session);
    if (!ref.mounted || request != _request) return;

    state = switch (result) {
      Left(value: final failure) => state.copyWith(
        loading: false,
        failure: failure,
      ),
      Right(value: final channels) => state.copyWith(
        loading: false,
        channels: channels,
      ),
    };
  }

  /// Actualizar a mano reintenta también los avatares que fallaron.
  Future<void> refresh() {
    ref.invalidate(channelAvatarProvider);
    return load();
  }
}
