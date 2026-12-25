import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/video.dart';

part 'playlist_videos_state.freezed.dart';

@freezed
abstract class PlaylistVideosState with _$PlaylistVideosState {
  const factory PlaylistVideosState({
    @Default(<Video>[]) List<Video> videos,
    @Default(0) int page,
    @Default(false) bool hasMore,
    @Default(true) bool loading,
    Failure? failure,
  }) = _PlaylistVideosState;
}
