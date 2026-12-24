import 'package:podtube/app/application/models/episode.dart';

abstract class EpisodesRepository {
  /// Episodios descargados, del más reciente al más antiguo.
  Future<List<Episode>> getAll();
}
