import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podtube/app/providers.dart';
import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/presentation/global/controllers/session/state/session_state.dart';
import 'package:podtube/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podtube/app/presentation/global/text/texts.dart';

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);

final hasSessionProvider = Provider<bool>(
  (ref) => ref.watch(
    sessionControllerProvider.select((state) => state.session != null),
  ),
);

class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() {
    final links = ref.watch(sessionRepositoryProvider).links.listen(_onLink);
    ref.onDispose(links.cancel);

    // El token es de una instancia: al cambiarla, se cierra la sesión.
    ref.listen(
      settingsControllerProvider.select((settings) => settings.instanceUrl),
      (previous, next) {
        if (previous != null && previous != next) _logout(previous);
      },
    );

    return SessionState(session: ref.watch(initialSessionProvider));
  }

  String? get _instanceUrl => ref.read(settingsControllerProvider).instanceUrl;

  Future<void> login() async {
    final url = _instanceUrl;
    if (url == null) return;

    state = state.copyWith(message: null);
    final result = await ref.read(sessionRepositoryProvider).startLogin(url);
    if (result case Left(value: final failure)) {
      state = state.copyWith(message: failure.message);
    }
  }

  Future<void> logout() async {
    final url = _instanceUrl;
    if (url != null) await _logout(url);
  }

  Future<void> _logout(String instanceUrl) async {
    final session = state.session;
    if (session == null) return;

    state = const SessionState(busy: true);
    final revoked = await ref
        .read(sessionRepositoryProvider)
        .logout(instanceUrl, session);
    state = SessionState(message: revoked ? null : notRevokedMsg);
  }

  Future<void> _onLink(Uri link) async {
    final url = _instanceUrl;
    if (url == null) return;

    state = state.copyWith(busy: true);
    final result = await ref
        .read(sessionRepositoryProvider)
        .completeLogin(url, link);

    state = switch (result) {
      null => state.copyWith(busy: false),
      Left(value: final failure) => state.copyWith(
        busy: false,
        message: failure.message,
      ),
      Right(value: final session) => SessionState(session: session),
    };
  }
}
