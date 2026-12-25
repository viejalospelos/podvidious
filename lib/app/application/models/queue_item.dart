import 'package:podvidious/app/application/models/video.dart';
import 'package:podvidious/app/core/failure/failure.dart';

/// El audio ya descargado de un vídeo.
class AudioFile {
  const AudioFile({
    required this.path,
    required this.ext,
    required this.codec,
    required this.bitrate,
    required this.size,
  });

  factory AudioFile.fromJson(Map<String, dynamic> json) => AudioFile(
    path: json['path'] as String,
    ext: json['ext'] as String,
    codec: json['codec'] as String,
    bitrate: json['bitrate'] as int,
    size: json['size'] as int,
  );

  final String path;
  final String ext;
  final String codec;

  /// kbps reales del formato descargado.
  final int bitrate;
  final int size;

  Map<String, dynamic> toJson() => {
    'path': path,
    'ext': ext,
    'codec': codec,
    'bitrate': bitrate,
    'size': size,
  };
}

class QueueItem {
  const QueueItem(this.video, {this.audio, this.failure});

  factory QueueItem.fromJson(Map<String, dynamic> json) {
    final audio = json['audio'] as Map<String, dynamic>?;
    final failure = json['failure'] as Map<String, dynamic>?;
    return QueueItem(
      Video.fromJson(json['video'] as Map<String, dynamic>),
      audio: audio == null ? null : AudioFile.fromJson(audio),
      failure: failure == null
          ? null
          : Failure(
              FailureCode.values.asNameMap()[failure['code']] ??
                  FailureCode.engine,
              failure['detail'] as String,
            ),
    );
  }

  final Video video;

  /// `null` si todavía no se ha descargado.
  final AudioFile? audio;

  /// Por qué falló la última descarga.
  final Failure? failure;

  String get id => video.id;

  Map<String, dynamic> toJson() => {
    'video': video.toJson(),
    'audio': audio?.toJson(),
    if (failure case final Failure failure)
      'failure': {'code': failure.code.name, 'detail': failure.detail},
  };
}
