import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:podvidious/app/application/contracts/queue_repository.dart';
import 'package:podvidious/app/application/models/queue_item.dart';
import 'package:podvidious/app/infrastructure/services/database/app_database.dart';

class QueueRepositoryImpl implements QueueRepository {
  QueueRepositoryImpl(this._database);

  final AppDatabase _database;

  @override
  Future<List<QueueItem>> load() async {
    final entries = await (_database.select(
      _database.queueEntries,
    )..orderBy([(e) => OrderingTerm(expression: e.position)])).get();

    final items = <QueueItem>[];
    for (final entry in entries) {
      try {
        items.add(
          QueueItem.fromJson(jsonDecode(entry.data) as Map<String, dynamic>),
        );
      } catch (e) {
        debugPrint('Elemento de la cola ilegible (${entry.videoId}): $e');
      }
    }
    return items;
  }

  @override
  Future<void> save(List<QueueItem> items) => _database.transaction(() async {
    await _database.delete(_database.queueEntries).go();
    await _database.batch((batch) {
      batch.insertAll(_database.queueEntries, [
        for (final (position, item) in items.indexed)
          QueueEntriesCompanion.insert(
            videoId: item.id,
            position: position,
            data: jsonEncode(item.toJson()),
          ),
      ]);
    });
  });

  @override
  Future<Set<String>> noAudio() async {
    final entries = await _database.select(_database.noAudioEntries).get();
    return {for (final entry in entries) entry.videoId};
  }

  @override
  Future<void> saveNoAudio(Set<String> videoIds) =>
      _database.transaction(() async {
        await _database.delete(_database.noAudioEntries).go();
        await _database.batch((batch) {
          batch.insertAll(_database.noAudioEntries, [
            for (final id in videoIds)
              NoAudioEntriesCompanion.insert(videoId: id),
          ]);
        });
      });
}
