import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podtube/app/application/contracts/download_engine.dart';
import 'package:podtube/app/application/contracts/channel_repository.dart';
import 'package:podtube/app/application/contracts/episodes_repository.dart';
import 'package:podtube/app/application/contracts/instance_repository.dart';
import 'package:podtube/app/application/contracts/playlist_repository.dart';
import 'package:podtube/app/application/contracts/session_repository.dart';
import 'package:podtube/app/application/contracts/video_repository.dart';
import 'package:podtube/app/application/contracts/settings_repository.dart';
import 'package:podtube/app/application/models/app_settings.dart';
import 'package:podtube/app/application/models/session.dart';
import 'package:podtube/app/infrastructure/gateways_imp/download_engine_impl.dart';
import 'package:podtube/app/infrastructure/gateways_imp/channel_repository_impl.dart';
import 'package:podtube/app/infrastructure/gateways_imp/episodes_repository_impl.dart';
import 'package:podtube/app/infrastructure/gateways_imp/instance_repository_impl.dart';
import 'package:podtube/app/infrastructure/gateways_imp/playlist_repository_impl.dart';
import 'package:podtube/app/infrastructure/gateways_imp/video_repository_impl.dart';

final downloadEngineProvider = Provider<DownloadEngine>(
  (ref) => DownloadEngineImpl(),
);

final episodesRepositoryProvider = Provider<EpisodesRepository>(
  (ref) => EpisodesRepositoryImpl(ref.watch(downloadEngineProvider)),
);

/// Se sobrescribe en `main`, porque `AudioService.init` es asíncrono.
final audioHandlerProvider = Provider<AudioHandler>(
  (ref) => throw UnimplementedError(),
);

/// Se sobrescriben en `main`, que abre la base de datos antes de arrancar.
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => throw UnimplementedError(),
);

final initialSettingsProvider = Provider<AppSettings>(
  (ref) => const AppSettings(),
);

final instanceRepositoryProvider = Provider<InstanceRepository>(
  (ref) => InstanceRepositoryImpl(),
);

/// Se sobrescribe en `main`: necesita el navegador y los enlaces del sistema.
final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => throw UnimplementedError(),
);

final initialSessionProvider = Provider<Session?>((ref) => null);

final videoRepositoryProvider = Provider<VideoRepository>(
  (ref) => VideoRepositoryImpl(),
);

final channelRepositoryProvider = Provider<ChannelRepository>(
  (ref) => ChannelRepositoryImpl(),
);

final playlistRepositoryProvider = Provider<PlaylistRepository>(
  (ref) => PlaylistRepositoryImpl(),
);
