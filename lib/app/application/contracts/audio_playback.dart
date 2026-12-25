import 'package:podvidious/app/application/models/queue_item.dart';

abstract class AudioPlayback {
  /// El vídeo cargado en el reproductor, suene o esté en pausa.
  String? get currentId;

  /// El id de cada vídeo que se escucha hasta el final.
  Stream<String> get completed;

  /// Reproduce un elemento ya descargado; si es el cargado, continúa.
  Future<void> play(QueueItem item);

  Future<void> pause();
  Future<void> stop();
}
