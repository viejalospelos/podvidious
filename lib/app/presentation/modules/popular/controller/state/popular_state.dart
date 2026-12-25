import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/video.dart';

part 'popular_state.freezed.dart';

@freezed
abstract class PopularState with _$PopularState {
  const factory PopularState({
    @Default(<Video>[]) List<Video> videos,
    @Default(true) bool loading,
    Failure? failure,
  }) = _PopularState;
}
