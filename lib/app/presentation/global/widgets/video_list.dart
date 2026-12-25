import 'package:flutter/material.dart';
import 'package:podtube/app/core/failure/failure.dart';
import 'package:podtube/app/application/models/video.dart';
import 'package:podtube/app/generated/translations.g.dart';
import 'package:podtube/app/presentation/global/widgets/failure_view.dart';
import 'package:podtube/app/presentation/global/widgets/video_tile.dart';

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

      // Desplazable aunque esté vacía, para poder deslizar y actualizar.
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: state),
          ),
        ],
      );
    }

    final hasFooter = failure != null || onEndReached != null;

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: videos.length + (hasFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < videos.length) {
          return VideoTile(
            videos[index],
            // Reproducir y encolar llegan en el paso 8.
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.t.global.comingSoon)),
            ),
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
