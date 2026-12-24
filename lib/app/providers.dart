import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podtube/app/application/contracts/download_engine.dart';
import 'package:podtube/app/application/contracts/episodes_repository.dart';
import 'package:podtube/app/application/contracts/instance_repository.dart';
import 'package:podtube/app/application/contracts/settings_repository.dart';
import 'package:podtube/app/application/models/app_settings.dart';
import 'package:podtube/app/infrastructure/gateways_imp/download_engine_impl.dart';
import 'package:podtube/app/infrastructure/gateways_imp/episodes_repository_impl.dart';
import 'package:podtube/app/infrastructure/gateways_imp/instance_repository_impl.dart';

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

/// Hasta que exista el login, nunca hay sesión.
final hasSessionProvider = Provider<bool>((ref) => false);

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
