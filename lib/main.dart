import 'package:flutter/material.dart';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podtube/app/my_app.dart';
import 'package:podtube/app/providers.dart';
import 'package:podtube/app/infrastructure/services/audio/podtube_audio_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.speech());

  final audioHandler = await AudioService.init(
    builder: PodtubeAudioHandler.new,
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.podtube.app.audio',
      androidNotificationChannelName: 'Reproducción',
    ),
  );

  // El contenedor es del proceso, no de la interfaz: lo que no dependa de una
  // pantalla (audio, cola) se lee desde aquí.
  final container = ProviderContainer(
    overrides: [audioHandlerProvider.overrideWithValue(audioHandler)],
  );

  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));
}
