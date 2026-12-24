import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:podtube/app/application/models/audio_quality.dart';
import 'package:podtube/app/application/models/download_task.dart';
import 'package:podtube/app/application/models/engine_versions.dart';
import 'package:podtube/app/application/models/episode.dart';

part 'prototype_state.freezed.dart';

@freezed
abstract class PrototypeState with _$PrototypeState {
  const factory PrototypeState({
    @Default(AudioQuality.high) AudioQuality quality,
    @Default(<int, DownloadTask>{}) Map<int, DownloadTask> tasks,
    @Default(<Episode>[]) List<Episode> episodes,
    EngineVersions? versions,
    String? engineError,
    @Default(false) bool updating,
  }) = _PrototypeState;
}
