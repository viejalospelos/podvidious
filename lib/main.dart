import 'package:flutter/material.dart';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:app_links/app_links.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/my_app.dart';
import 'package:podvidious/app/providers.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/controllers/queue/queue_controller.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/apply_language.dart';
import 'package:podvidious/app/infrastructure/gateways_imp/queue_repository_impl.dart';
import 'package:podvidious/app/infrastructure/gateways_imp/session_repository_impl.dart';
import 'package:podvidious/app/infrastructure/gateways_imp/settings_repository_impl.dart';
import 'package:podvidious/app/infrastructure/services/database/app_database.dart';
import 'package:podvidious/app/infrastructure/services/audio/podvidious_audio_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.speech());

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

  // El contenedor es del proceso, no de la interfaz: lo que no dependa de una
  // pantalla (audio, cola) se lee desde aquí.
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

  // La cola se carga aunque no se abra ninguna pantalla.
  await container.read(playQueueProvider).restore();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: TranslationProvider(child: const MyApp()),
    ),
  );
}
