import 'dart:async';

import 'package:flutter/material.dart';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:app_links/app_links.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/bootstrap.dart';
import 'package:podvidious/app/presentation/global/utils/native_licenses.dart';
import 'package:podvidious/app/presentation/modules/splash/views/splash_view.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/controllers/queue/queue_controller.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/apply_language.dart';
import 'package:podvidious/app/infrastructure/gateways_imp/queue_repository_impl.dart';
import 'package:podvidious/app/infrastructure/gateways_imp/session_repository_impl.dart';
import 'package:podvidious/app/infrastructure/gateways_imp/settings_repository_impl.dart';
import 'package:podvidious/app/infrastructure/services/database/app_database.dart';
import 'package:podvidious/app/infrastructure/services/audio/podvidious_audio_handler.dart';

void main() {
  final binding = WidgetsFlutterBinding.ensureInitialized();

  registerNativeLicenses();

  // Hasta que el icono esté cargado se sigue viendo la pantalla de Android: así
  // no hay un parpadeo en blanco entre las dos.
  binding.deferFirstFrame();
  SplashView.icon
      .resolve(ImageConfiguration.empty)
      .addListener(
        ImageStreamListener(
          (_, _) => binding.allowFirstFrame(),
          onError: (_, _) => binding.allowFirstFrame(),
        ),
      );

  runApp(
    Bootstrap(
      initialize: _initialize,
      // El tiempo cuenta desde que la barra está en pantalla.
      minimum: const Duration(seconds: 2),
      visible: binding.waitUntilFirstFrameRasterized,
    ),
  );
}

/// Todo lo que hace falta antes de enseñar la primera pantalla.
Future<ProviderContainer> _initialize() async {
  final session = await AudioSession.instance;
  // `music` y no `speech`: así una notificación solo baja el volumen. Declarado
  // como voz, Android no atenúa y el audio se corta.
  await session.configure(const AudioSessionConfiguration.music());

  final database = AppDatabase();
  final settingsRepository = SettingsRepositoryImpl(database);
  final settings = await settingsRepository.load();
  applyLanguage(settings.languageCode);

  final audioHandler = await AudioService.init(
    builder: PodvidiousAudioHandler.new,
    config: AudioServiceConfig(
      androidNotificationChannelId: 'com.podvidious.app.audio',
      androidNotificationChannelName: t.global.playbackChannel,
      androidNotificationIcon: 'drawable/ic_stat_app',
    ),
  );

  final sessionRepository = SessionRepositoryImpl(
    links: AppLinks().uriLinkStream,
    openBrowser: (url) => launchUrl(url, mode: LaunchMode.externalApplication),
  );
  final savedSession = await sessionRepository.load();

  final container = ProviderContainer(
    overrides: [
      audioHandlerProvider.overrideWithValue(audioHandler),
      settingsRepositoryProvider.overrideWithValue(settingsRepository),
      initialSettingsProvider.overrideWithValue(settings),
      sessionRepositoryProvider.overrideWithValue(sessionRepository),
      initialSessionProvider.overrideWithValue(savedSession),
      queueRepositoryProvider.overrideWithValue(QueueRepositoryImpl(database)),
    ],
  );

  // La cola se carga aunque no se abra ninguna pantalla, sin retener el
  // arranque.
  unawaited(container.read(playQueueProvider).restore());

  return container;
}
