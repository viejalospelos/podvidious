import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:podvidious/app/application/contracts/audio_files.dart';

/// Los archivos en la carpeta que usa el motor de descarga.
class AudioFilesImpl implements AudioFiles {
  AudioFilesImpl(this._directory);

  final Future<String> Function() _directory;

  @override
  Future<bool> exists(String path) => File(path).exists();

  @override
  Future<void> delete(String videoId) => _delete((id) => id == videoId);

  @override
  Future<void> deleteAllExcept(Set<String> videoIds) =>
      _delete((id) => !videoIds.contains(id));

  Future<void> _delete(bool Function(String videoId) matches) async {
    final directory = Directory(await _directory());
    if (!await directory.exists()) return;

    await for (final file in directory.list()) {
      if (file is! File) continue;
      // Los ids de YouTube no llevan puntos.
      final name = file.uri.pathSegments.last;
      if (!matches(name.split('.').first)) continue;
      try {
        await file.delete();
      } on FileSystemException catch (e) {
        debugPrint('No se pudo borrar ${file.path}: $e');
      }
    }
  }
}
