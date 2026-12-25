import 'package:flutter/material.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/video.dart';
import 'package:podvidious/app/presentation/global/widgets/failure_view.dart';
import 'package:podvidious/app/presentation/global/widgets/centered_scrollable.dart';
import 'package:podvidious/app/presentation/global/widgets/video_tile.dart';
import 'package:podvidious/app/presentation/global/widgets/open_video.dart';

/// Lista de vídeos con sus estados: cargando, fallo, vacía y más páginas.
class VideoList extends StatelessWidget {
  const VideoList({
    super.key,
    required this.videos,
    required this.loading,
    required this.failure,
    required this.emptyMessage,
    required this.onRetry,
    this.onEndReached,
  });

  final List<Video> videos;
  final bool loading;
  final Failure? failure;
  final String emptyMessage;
  final VoidCallback onRetry;

  /// Se llama al llegar al final, si hay más páginas.
  final VoidCallback? onEndReached;

  @override
  Widget build(BuildContext context) {
    final failure = this.failure;

    if (videos.isEmpty) {
      final Widget state = loading
          ? const CircularProgressIndicator()
          : failure != null
          ? FailureView(failure, onRetry: onRetry)
          : Text(emptyMessage);

      return CenteredScrollable(child: state);
    }

    final hasFooter = failure != null || onEndReached != null;

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: videos.length + (hasFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < videos.length) {
          return VideoTile(
            videos[index],
            onTap: () => openVideo(context, videos[index]),
          );
        }
        if (failure != null) return FailureView(failure, onRetry: onRetry);

        // El pie solo se construye al acercarse al final.
        WidgetsBinding.instance.addPostFrameCallback((_) => onEndReached!());
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
