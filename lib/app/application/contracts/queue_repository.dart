import 'package:podvidious/app/application/models/queue_item.dart';

abstract class QueueRepository {
  Future<List<QueueItem>> load();
  Future<void> save(List<QueueItem> items);

  Future<Set<String>> noAudio();
  Future<void> saveNoAudio(Set<String> videoIds);
}
