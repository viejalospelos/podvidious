import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:audio_service/audio_service.dart';
import 'package:dio/dio.dart';
import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/contracts/download_engine.dart';
import 'package:podvidious/app/application/contracts/channel_repository.dart';
import 'package:podvidious/app/application/models/channel.dart';
import 'package:podvidious/app/application/models/video_page.dart';
import 'package:podvidious/app/application/models/video_availability.dart';
import 'package:podvidious/app/application/services/channel_timeline.dart';
import 'package:podvidious/app/application/contracts/instance_repository.dart';
import 'package:podvidious/app/application/contracts/playlist_repository.dart';
import 'package:podvidious/app/application/models/playlist.dart';
import 'package:podvidious/app/application/contracts/session_repository.dart';
import 'package:podvidious/app/application/contracts/video_repository.dart';
import 'package:podvidious/app/application/models/video.dart';
import 'package:podvidious/app/application/models/session.dart';
import 'package:podvidious/app/application/contracts/settings_repository.dart';
import 'package:podvidious/app/application/models/app_settings.dart';
import 'package:podvidious/app/application/models/audio_quality.dart';
import 'package:podvidious/app/application/models/download_task.dart';
import 'package:podvidious/app/application/models/audio_variant.dart';
import 'package:podvidious/app/application/models/episode.dart';
import 'package:podvidious/app/application/models/queue_item.dart';
import 'package:podvidious/app/application/contracts/audio_files.dart';
import 'package:podvidious/app/application/contracts/queue_repository.dart';
import 'package:podvidious/app/application/models/engine_versions.dart';

class FakeAudioHandler extends BaseAudioHandler {
  final played = <String>[];

  @override
  Future<void> playMediaItem(MediaItem mediaItem) async {
    this.mediaItem.add(mediaItem);
    await play();
  }

  @override
  Future<void> play() async {
    played.add(mediaItem.value!.id);
    playbackState.add(
      PlaybackState(playing: true, processingState: AudioProcessingState.ready),
    );
  }

  @override
  Future<void> pause() async => playbackState.add(
    PlaybackState(processingState: AudioProcessingState.ready),
  );

  bool get isPlaying => playbackState.value.playing;

  /// Como si el audio llegara al final.
  void finish() => playbackState.add(
    PlaybackState(
      playing: true,
      processingState: AudioProcessingState.completed,
    ),
  );

  @override
  Future<void> stop() async {
    mediaItem.add(null);
    playbackState.add(PlaybackState());
  }
}

class FakeDownloadEngine implements DownloadEngine {
  final events = StreamController<DownloadTask>.broadcast(sync: true);

  /// Lo pedido: vídeo, calidad y volumen. La tarea n es la posición n.
  final enqueued = <(String, AudioQuality, AudioVariant)>[];
  final cancelled = <int>[];

  @override
  Stream<DownloadTask> get tasks => events.stream;

  @override
  Future<Either<Failure, int>> enqueue(
    String url,
    AudioQuality quality,
    AudioVariant variant,
  ) async {
    enqueued.add((Uri.parse(url).queryParameters['v']!, quality, variant));
    return Either.right(enqueued.length);
  }

  @override
  Future<void> cancel(int taskId) async => cancelled.add(taskId);

  /// Avisa de que la tarea [id] va por [progress] de 100.
  void advance(int id, int progress) =>
      events.add(_task(id, DownloadStatus.downloading, downloaded: progress));

  void complete(int id) => events.add(
    _task(id, DownloadStatus.done, episode: episode(enqueued[id - 1].$1)),
  );

  void fail(int id, FailureCode code) =>
      events.add(_task(id, DownloadStatus.error, failure: Failure(code)));

  DownloadTask _task(
    int id,
    DownloadStatus status, {
    int downloaded = 0,
    Episode? episode,
    Failure? failure,
  }) => DownloadTask(
    id: id,
    url: '',
    status: status,
    downloaded: downloaded,
    total: 100,
    episode: episode,
    failure: failure,
  );

  @override
  Future<String> audioDirectory() async => '';

  @override
  Future<Either<Failure, EngineVersions>> versions() async => Either.right(
    EngineVersions(active: '2026.1.1', bundled: '2026.1.1', pending: pending),
  );

  /// Lo que responderá `update`.
  Either<Failure, ({bool updated, String version})> updateResult = Either.right(
    (updated: false, version: '2026.1.1'),
  );
  String? pending;
  int updates = 0;
  int restarts = 0;

  @override
  Future<Either<Failure, ({bool updated, String version})>> update() async {
    updates++;
    if (updateResult case Right(value: (updated: true, :final version))) {
      pending = version;
    }
    return updateResult;
  }

  String? language = 'sin cambiar';

  @override
  Future<void> setNotificationLanguage(String? code) async => language = code;

  @override
  Future<void> restart() async => restarts++;
}

class FakeSettingsRepository implements SettingsRepository {
  AppSettings saved = const AppSettings();

  @override
  Future<AppSettings> load() async => saved;

  @override
  Future<void> save(AppSettings settings) async => saved = settings;
}

class FakeInstanceRepository implements InstanceRepository {
  FakeInstanceRepository({this.error});

  final FailureCode? error;
  final checked = <String>[];

  @override
  Future<Either<Failure, String>> check(String instanceUrl) async {
    checked.add(instanceUrl);
    return error == null
        ? Either.right('2026.1.1')
        : Either.left(Failure(error!));
  }
}

class FakeSessionRepository implements SessionRepository {
  final incoming = StreamController<Uri>.broadcast();
  String? started;

  @override
  Stream<Uri> get links => incoming.stream;

  @override
  Future<Session?> load() async => null;

  @override
  Future<Either<Failure, void>> startLogin(String instanceUrl) async {
    started = instanceUrl;
    return Either.right(null);
  }

  @override
  Future<Either<Failure, Session>?> completeLogin(
    String instanceUrl,
    Uri link,
  ) async =>
      Either.right(const Session(token: 't', sessionId: 's', username: 'pepe'));

  @override
  Future<bool> logout(String instanceUrl, Session session) async => true;
}

Video video(
  String id, {
  DateTime? published,
  bool live = false,
  bool upcoming = false,
  bool recorded = false,
  bool partial = false,
  int? views,
  Duration duration = const Duration(minutes: 62, seconds: 3),
}) => Video(
  id: id,
  title: 'Vídeo $id',
  author: 'Canal',
  authorId: 'UC',
  duration: duration,
  recorded: recorded,
  partial: partial,
  views: views,
  published: published,
  live: live,
  upcoming: upcoming,
);

class FakeVideoRepository implements VideoRepository {
  FakeVideoRepository({
    this.popularVideos = const [],
    this.pages = const [],
    this.feedPages = const [],
  });

  final List<List<Video>> feedPages;
  final feedRequested = <int>[];

  List<Video> popularVideos;
  final List<List<Video>> pages;
  FailureCode? error;
  final searched = <(String, int)>[];
  VideoAvailability reason = VideoAvailability.upcoming;
  final asked = <String>[];

  @override
  Future<Either<Failure, VideoAvailability>> availability(
    String instanceUrl,
    String videoId,
  ) async {
    asked.add(videoId);
    return Either.right(reason);
  }

  @override
  Future<Either<Failure, List<Video>>> feed(
    String instanceUrl,
    Session session, {
    int page = 1,
  }) async {
    feedRequested.add(page);
    if (error != null) return Either.left(Failure(error!));
    return Either.right(
      page <= feedPages.length ? feedPages[page - 1] : const [],
    );
  }

  @override
  Future<Either<Failure, List<Video>>> popular(String instanceUrl) async =>
      error == null
      ? Either.right(popularVideos)
      : Either.left(Failure(error!));

  @override
  Future<Either<Failure, List<Video>>> search(
    String instanceUrl,
    String query, {
    int page = 1,
  }) async {
    searched.add((query, page));
    if (error != null) return Either.left(Failure(error!));
    return Either.right(page <= pages.length ? pages[page - 1] : const []);
  }
}

/// Responde con el estado y el JSON indicados para cada ruta.
class RoutesAdapter implements HttpClientAdapter {
  RoutesAdapter(this.routes);

  final Map<String, (int, Object)> routes;
  final requests = <Uri>[];
  final headers = <Map<String, dynamic>>[];
  final methods = <String>[];
  final bodies = <Object?>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.uri);
    headers.add(options.headers);
    methods.add(options.method);
    bodies.add(options.data);
    final (status, body) = routes[options.uri.path]!;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class FakeChannelRepository implements ChannelRepository {
  FakeChannelRepository({
    this.channels = const [],
    this.pages = const [],
    this.streams = const [],
  });

  /// Tandas de directos grabados.
  final List<List<Video>> streams;

  List<Channel> channels;

  /// La continuación de cada tanda es el índice de la siguiente.
  final List<List<Video>> pages;
  FailureCode? error;
  final requested = <String?>[];

  @override
  Future<Either<Failure, List<Channel>>> subscriptions(
    String instanceUrl,
    Session session,
  ) async =>
      error == null ? Either.right(channels) : Either.left(Failure(error!));

  /// Lo que pasaría al intentar cambiar una suscripción.
  FailureCode? writeError;

  @override
  Future<Either<Failure, void>> subscribe(
    String instanceUrl,
    Session session,
    String channelId,
  ) async {
    if (writeError != null) return Either.left(Failure(writeError!));
    channels = [...channels, Channel(id: channelId, name: 'Canal')];
    return Either.right(null);
  }

  @override
  Future<Either<Failure, void>> unsubscribe(
    String instanceUrl,
    Session session,
    String channelId,
  ) async {
    if (writeError != null) return Either.left(Failure(writeError!));
    channels = [
      for (final channel in channels)
        if (channel.id != channelId) channel,
    ];
    return Either.right(null);
  }

  @override
  Future<Either<Failure, VideoPage>> videos(
    String instanceUrl,
    String channelId, {
    ChannelSource source = ChannelSource.videos,
    String? continuation,
  }) async {
    final videoSource = source == ChannelSource.videos;
    final pages = videoSource ? this.pages : streams;
    if (videoSource) requested.add(continuation);
    if (error != null) return Either.left(Failure(error!));

    final index = int.parse(continuation ?? '0');
    if (index >= pages.length) return Either.right(const VideoPage([]));
    return Either.right(
      VideoPage(
        pages[index],
        continuation: index + 1 < pages.length ? '${index + 1}' : null,
      ),
    );
  }

  @override
  Future<String?> avatar(String instanceUrl, String channelId) async => null;
}

class FakePlaylistRepository implements PlaylistRepository {
  FakePlaylistRepository({this.lists = const [], this.pages = const []});

  final List<Playlist> lists;
  final List<List<Video>> pages;
  FailureCode? error;
  final requested = <(String, int)>[];

  final created = <String>[];
  final addedVideos = <String>[];
  final deletedLists = <String>[];

  /// Vídeos que la instancia no deja añadir.
  final rejected = <String>{};

  @override
  Future<Either<Failure, String>> create(
    String instanceUrl,
    Session session,
    String title,
  ) async {
    if (error != null) return Either.left(Failure(error!));
    created.add(title);
    return Either.right('IVPL-nueva');
  }

  @override
  Future<Either<Failure, void>> addVideo(
    String instanceUrl,
    Session session,
    String playlistId,
    String videoId,
  ) async {
    if (rejected.contains(videoId)) {
      return Either.left(const Failure(FailureCode.instanceError));
    }
    addedVideos.add(videoId);
    return Either.right(null);
  }

  @override
  Future<Either<Failure, void>> delete(
    String instanceUrl,
    Session session,
    String playlistId,
  ) async {
    if (error != null) return Either.left(Failure(error!));
    deletedLists.add(playlistId);
    return Either.right(null);
  }

  @override
  Future<Either<Failure, List<Playlist>>> playlists(
    String instanceUrl,
    Session session,
  ) async => error == null ? Either.right(lists) : Either.left(Failure(error!));

  @override
  Future<Either<Failure, List<Video>>> videos(
    String instanceUrl,
    Session session,
    String playlistId, {
    int page = 1,
  }) async {
    requested.add((playlistId, page));
    return Either.right(page <= pages.length ? pages[page - 1] : const []);
  }
}

Episode episode(String id) => Episode(
  id: id,
  title: 'Vídeo $id',
  author: 'Canal',
  duration: const Duration(minutes: 1),
  path: '/audio/$id.m4a',
  ext: 'm4a',
  codec: 'aac',
  bitrate: 129,
  size: 5 * 1024 * 1024,
  downloadedAt: 0,
  startupSeconds: 0,
  totalSeconds: 0,
);

AudioFile audioFile(String id) => AudioFile(
  path: '/audio/$id.m4a',
  ext: 'm4a',
  codec: 'aac',
  bitrate: 129,
  size: 5 * 1024 * 1024,
);

class FakeQueueRepository implements QueueRepository {
  FakeQueueRepository([this.items = const []]);

  List<QueueItem> items;
  Set<String> withoutAudio = {};

  @override
  Future<List<QueueItem>> load() async => items;

  @override
  Future<void> save(List<QueueItem> items) async => this.items = items;

  @override
  Future<Set<String>> noAudio() async => withoutAudio;

  @override
  Future<void> saveNoAudio(Set<String> videoIds) async =>
      withoutAudio = videoIds;
}

/// Apunta lo que se borra.
class FakeAudioFiles implements AudioFiles {
  final missing = <String>{};
  final deleted = <String>[];
  final kept = <Set<String>>[];

  @override
  Future<bool> exists(String path) async => !missing.contains(path);

  @override
  Future<void> delete(String videoId) async => deleted.add(videoId);

  @override
  Future<void> deleteAllExcept(Set<String> videoIds) async =>
      kept.add(videoIds);
}
