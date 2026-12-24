import 'package:freezed_annotation/freezed_annotation.dart';

part 'setup_state.freezed.dart';

@freezed
abstract class SetupState with _$SetupState {
  const factory SetupState({@Default(false) bool checking, String? error}) =
      _SetupState;
}
