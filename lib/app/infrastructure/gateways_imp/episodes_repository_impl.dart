import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:podtube/app/application/contracts/download_engine.dart';
import 'package:podtube/app/application/contracts/episodes_repository.dart';
import 'package:podtube/app/application/models/episode.dart';

/// En el prototipo cada episodio es un JSON junto a su audio. La base de datos
/// (drift) llega con la cola.
class EpisodesRepositoryImpl implements EpisodesRepository {
  EpisodesRepositoryImpl(this._engine);

  final DownloadEngine _engine;

  @override
  Future<List<Episode>> getAll() async {
    final directory = Directory(await _engine.audioDirectory());
    final episodes = <Episode>[];

    await for (final file in directory.list()) {
      if (file is! File || !file.path.endsWith('.json')) continue;
      try {
        final episode = Episode.fromJson(
          jsonDecode(await file.readAsString()) as Map<String, dynamic>,
        );
        if (await File(episode.path).exists()) episodes.add(episode);
      } catch (e) {
        debugPrint('Episodio ilegible en ${file.path}: $e');
      }
    }

    return episodes..sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
  }
}
