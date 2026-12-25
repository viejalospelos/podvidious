import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:audio_service/audio_service.dart';
import 'package:dio/dio.dart';
import 'package:podtube/app/core/either/either.dart';
import 'package:podtube/app/core/failure/failure.dart';
import 'package:podtube/app/application/contracts/download_engine.dart';
import 'package:podtube/app/application/contracts/channel_repository.dart';
import 'package:podtube/app/application/models/channel.dart';
import 'package:podtube/app/application/models/video_page.dart';
import 'package:podtube/app/application/models/video_availability.dart';
import 'package:podtube/app/application/services/channel_timeline.dart';
import 'package:podtube/app/application/contracts/instance_repository.dart';
import 'package:podtube/app/application/contracts/playlist_repository.dart';
import 'package:podtube/app/application/models/playlist.dart';
import 'package:podtube/app/application/contracts/session_repository.dart';
import 'package:podtube/app/application/contracts/video_repository.dart';
import 'package:podtube/app/application/models/video.dart';
import 'package:podtube/app/application/models/session.dart';
import 'package:podtube/app/application/contracts/settings_repository.dart';
import 'package:podtube/app/application/models/app_settings.dart';
import 'package:podtube/app/application/models/audio_quality.dart';
import 'package:podtube/app/application/models/download_task.dart';
import 'package:podtube/app/application/models/engine_versions.dart';

class FakeAudioHandler extends BaseAudioHandler {}

class FakeDownloadEngine implements DownloadEngine {
  @override
  Stream<DownloadTask> get tasks => const Stream.empty();

  @override
  Future<Either<Failure, int>> enqueue(
    String url,
    AudioQuality quality,
  ) async => Either.right(1);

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
  int restarts = 0;

  @override
  Future<Either<Failure, ({bool updated, String version})>> update() async {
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

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.uri);
    headers.add(options.headers);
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
