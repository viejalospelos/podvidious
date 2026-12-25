// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'engine_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EngineState {

 EngineVersions? get versions; Failure? get failure; bool get updating;
/// Create a copy of EngineState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EngineStateCopyWith<EngineState> get copyWith => _$EngineStateCopyWithImpl<EngineState>(this as EngineState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EngineState&&(identical(other.versions, versions) || other.versions == versions)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.updating, updating) || other.updating == updating));
}


@override
int get hashCode => Object.hash(runtimeType,versions,failure,updating);

@override
String toString() {
  return 'EngineState(versions: $versions, failure: $failure, updating: $updating)';
}


}

/// @nodoc
abstract mixin class $EngineStateCopyWith<$Res>  {
  factory $EngineStateCopyWith(EngineState value, $Res Function(EngineState) _then) = _$EngineStateCopyWithImpl;
@useResult
$Res call({
 EngineVersions? versions, Failure? failure, bool updating
});




}
/// @nodoc
class _$EngineStateCopyWithImpl<$Res>
    implements $EngineStateCopyWith<$Res> {
  _$EngineStateCopyWithImpl(this._self, this._then);

  final EngineState _self;
  final $Res Function(EngineState) _then;

/// Create a copy of EngineState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? versions = freezed,Object? failure = freezed,Object? updating = null,}) {
  return _then(_self.copyWith(
versions: freezed == versions ? _self.versions : versions // ignore: cast_nullable_to_non_nullable
as EngineVersions?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,updating: null == updating ? _self.updating : updating // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [EngineState].
extension EngineStatePatterns on EngineState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EngineState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EngineState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EngineState value)  $default,){
final _that = this;
switch (_that) {
case _EngineState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EngineState value)?  $default,){
final _that = this;
switch (_that) {
case _EngineState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( EngineVersions? versions,  Failure? failure,  bool updating)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EngineState() when $default != null:
return $default(_that.versions,_that.failure,_that.updating);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( EngineVersions? versions,  Failure? failure,  bool updating)  $default,) {final _that = this;
switch (_that) {
case _EngineState():
return $default(_that.versions,_that.failure,_that.updating);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( EngineVersions? versions,  Failure? failure,  bool updating)?  $default,) {final _that = this;
switch (_that) {
case _EngineState() when $default != null:
return $default(_that.versions,_that.failure,_that.updating);case _:
  return null;

}
}

}

/// @nodoc


class _EngineState implements EngineState {
  const _EngineState({this.versions, this.failure, this.updating = false});
  

@override final  EngineVersions? versions;
@override final  Failure? failure;
@override@JsonKey() final  bool updating;

/// Create a copy of EngineState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EngineStateCopyWith<_EngineState> get copyWith => __$EngineStateCopyWithImpl<_EngineState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EngineState&&(identical(other.versions, versions) || other.versions == versions)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.updating, updating) || other.updating == updating));
}


@override
int get hashCode => Object.hash(runtimeType,versions,failure,updating);

@override
String toString() {
  return 'EngineState(versions: $versions, failure: $failure, updating: $updating)';
}


}

/// @nodoc
abstract mixin class _$EngineStateCopyWith<$Res> implements $EngineStateCopyWith<$Res> {
  factory _$EngineStateCopyWith(_EngineState value, $Res Function(_EngineState) _then) = __$EngineStateCopyWithImpl;
@override @useResult
$Res call({
 EngineVersions? versions, Failure? failure, bool updating
});




}
/// @nodoc
class __$EngineStateCopyWithImpl<$Res>
    implements _$EngineStateCopyWith<$Res> {
  __$EngineStateCopyWithImpl(this._self, this._then);

  final _EngineState _self;
  final $Res Function(_EngineState) _then;

/// Create a copy of EngineState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? versions = freezed,Object? failure = freezed,Object? updating = null,}) {
  return _then(_EngineState(
versions: freezed == versions ? _self.versions : versions // ignore: cast_nullable_to_non_nullable
as EngineVersions?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,updating: null == updating ? _self.updating : updating // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
