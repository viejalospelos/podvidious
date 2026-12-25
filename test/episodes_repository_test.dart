import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:podtube/app/infrastructure/gateways_imp/episodes_repository_impl.dart';

import 'fakes.dart';

class FolderEngine extends FakeDownloadEngine {
  FolderEngine(this.folder);

  final String folder;

  @override
  Future<String> audioDirectory() async => folder;
}

void main() {
  test('lista los episodios con audio, del más nuevo al más viejo', () async {
    final folder = Directory.systemTemp.createTempSync('episodios');
    addTearDown(() => folder.deleteSync(recursive: true));

    void save(String id, int downloadedAt, {bool audio = true}) {
      final path = '${folder.path}/$id.m4a';
      if (audio) File(path).writeAsStringSync('audio');
      File('${folder.path}/$id.json').writeAsStringSync(
        jsonEncode({
          'id': id,
          'title': id,
          'author': '',
          'duration': 1,
          'path': path,
          'ext': 'm4a',
          'codec': '',
          'bitrate': 0,
          'size': 5,
          'downloadedAt': downloadedAt,
          'startupSeconds': 0,
          'totalSeconds': 0,
        }),
      );
    }

    save('viejo', 1);
    save('nuevo', 2);
    save('sin-audio', 3, audio: false);
    File('${folder.path}/roto.json').writeAsStringSync('{');

    final episodes = await EpisodesRepositoryImpl(
      FolderEngine(folder.path),
    ).getAll();

    expect(episodes.map((episode) => episode.id), ['nuevo', 'viejo']);
  });
}
