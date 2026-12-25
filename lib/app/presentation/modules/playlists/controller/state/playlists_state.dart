import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/playlist.dart';

part 'playlists_state.freezed.dart';

@freezed
abstract class PlaylistsState with _$PlaylistsState {
  const factory PlaylistsState({
    @Default(<Playlist>[]) List<Playlist> playlists,
    @Default(true) bool loading,
    Failure? failure,
  }) = _PlaylistsState;
}
