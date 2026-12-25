import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:podtube/app/application/models/session.dart';
import 'package:podtube/app/core/failure/failure.dart';

part 'session_state.freezed.dart';

@freezed
abstract class SessionState with _$SessionState {
  const factory SessionState({
    Session? session,

    /// Comprobando el token que ha vuelto del navegador, o cerrando sesión.
    @Default(false) bool busy,
    Failure? failure,
  }) = _SessionState;
}
