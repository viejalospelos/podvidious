import 'dart:convert';

import 'package:podvidious/app/application/models/episode.dart';
import 'package:podvidious/app/application/services/engine_failure.dart';
import 'package:podvidious/app/core/failure/failure.dart';

enum DownloadStatus { queued, downloading, done, error }

class DownloadTask {
  const DownloadTask({
    required this.id,
    required this.url,
    required this.status,
    required this.downloaded,
    required this.total,
    this.title,
    this.failure,
    this.episode,
  });

  factory DownloadTask.fromMap(Map<Object?, Object?> map) {
    final episode = map['episode'] as String?;
    final error = map['error'] as String?;
    return DownloadTask(
      id: map['id'] as int,
      url: map['url'] as String,
      status: DownloadStatus.values.byName(map['status'] as String),
      downloaded: map['downloaded'] as int,
      total: map['total'] as int,
      title: map['title'] as String?,
      failure: error == null ? null : engineFailure(error),
      episode: episode == null
          ? null
          : Episode.fromJson(jsonDecode(episode) as Map<String, dynamic>),
    );
  }

  final int id;
  final String url;
  final DownloadStatus status;
  final int downloaded;
  final int total;
  final String? title;
  final Failure? failure;
  final Episode? episode;

  /// De 0 a 1, o `null` si todavía no se conoce el tamaño.
  double? get progress => total > 0 ? (downloaded / total).clamp(0, 1) : null;
}
