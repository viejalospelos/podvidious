import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/services/channel_timeline.dart';

part 'channel_videos_state.freezed.dart';

@freezed
abstract class ChannelVideosState with _$ChannelVideosState {
  const factory ChannelVideosState({
    @Default(ChannelTimeline()) ChannelTimeline timeline,
    @Default(true) bool loading,
    Failure? failure,
  }) = _ChannelVideosState;
}
