import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podvidious/app/presentation/modules/popular/controller/state/popular_state.dart';

final popularControllerProvider =
    NotifierProvider<PopularController, PopularState>(PopularController.new);

class PopularController extends Notifier<PopularState> {
  late String? _instanceUrl;

  @override
  PopularState build() {
    // Al cambiar de instancia se vuelve a pedir.
    _instanceUrl = ref.watch(
      settingsControllerProvider.select((settings) => settings.instanceUrl),
    );
    Future.microtask(load);
    return const PopularState();
  }

  /// Carga o actualiza; lo que ya se ve se mantiene mientras tanto.
  Future<void> load() async {
    final url = _instanceUrl;
    if (url == null) return;

    state = state.copyWith(loading: true, failure: null);
    final result = await ref.read(videoRepositoryProvider).popular(url);
    if (!ref.mounted || url != _instanceUrl) return;

    state = switch (result) {
      Left(value: final failure) => state.copyWith(
        loading: false,
        failure: failure,
      ),
      Right(value: final videos) => state.copyWith(
        loading: false,
        videos: videos,
      ),
    };
  }
}
