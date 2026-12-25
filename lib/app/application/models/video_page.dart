import 'package:podvidious/app/application/models/video.dart';

/// Una tanda de vídeos y, si hay más, con qué pedir la siguiente.
class VideoPage {
  const VideoPage(this.videos, {this.continuation});

  final List<Video> videos;
  final String? continuation;
}
