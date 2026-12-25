import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/video.dart';

part 'feed_state.freezed.dart';

@freezed
abstract class FeedState with _$FeedState {
  const factory FeedState({
    @Default(<Video>[]) List<Video> videos,
    @Default(0) int page,
    @Default(false) bool hasMore,
    @Default(true) bool loading,
    Failure? failure,
  }) = _FeedState;
}
