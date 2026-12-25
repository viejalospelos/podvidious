import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/video.dart';

part 'search_state.freezed.dart';

@freezed
abstract class SearchState with _$SearchState {
  const factory SearchState({
    @Default('') String query,
    @Default(<Video>[]) List<Video> videos,
    @Default(0) int page,
    @Default(false) bool hasMore,
    @Default(false) bool loading,
    Failure? failure,
  }) = _SearchState;
}
