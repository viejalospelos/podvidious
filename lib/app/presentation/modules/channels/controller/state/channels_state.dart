import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/channel.dart';

part 'channels_state.freezed.dart';

@freezed
abstract class ChannelsState with _$ChannelsState {
  const factory ChannelsState({
    @Default(<Channel>[]) List<Channel> channels,
    @Default(true) bool loading,
    Failure? failure,
  }) = _ChannelsState;
}
