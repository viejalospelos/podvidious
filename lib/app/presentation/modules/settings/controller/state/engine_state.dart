import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:podtube/app/application/models/engine_versions.dart';
import 'package:podtube/app/core/failure/failure.dart';

part 'engine_state.freezed.dart';

@freezed
abstract class EngineState with _$EngineState {
  const factory EngineState({
    EngineVersions? versions,
    Failure? failure,
    @Default(false) bool updating,
  }) = _EngineState;
}
