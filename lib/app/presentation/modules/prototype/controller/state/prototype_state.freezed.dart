// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'prototype_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PrototypeState {

 AudioQuality get quality; Map<int, DownloadTask> get tasks; List<Episode> get episodes; EngineVersions? get versions; String? get engineError; bool get updating;
/// Create a copy of PrototypeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrototypeStateCopyWith<PrototypeState> get copyWith => _$PrototypeStateCopyWithImpl<PrototypeState>(this as PrototypeState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrototypeState&&(identical(other.quality, quality) || other.quality == quality)&&const DeepCollectionEquality().equals(other.tasks, tasks)&&const DeepCollectionEquality().equals(other.episodes, episodes)&&(identical(other.versions, versions) || other.versions == versions)&&(identical(other.engineError, engineError) || other.engineError == engineError)&&(identical(other.updating, updating) || other.updating == updating));
}


@override
int get hashCode => Object.hash(runtimeType,quality,const DeepCollectionEquality().hash(tasks),const DeepCollectionEquality().hash(episodes),versions,engineError,updating);

@override
String toString() {
  return 'PrototypeState(quality: $quality, tasks: $tasks, episodes: $episodes, versions: $versions, engineError: $engineError, updating: $updating)';
}


}

/// @nodoc
abstract mixin class $PrototypeStateCopyWith<$Res>  {
  factory $PrototypeStateCopyWith(PrototypeState value, $Res Function(PrototypeState) _then) = _$PrototypeStateCopyWithImpl;
@useResult
$Res call({
 AudioQuality quality, Map<int, DownloadTask> tasks, List<Episode> episodes, EngineVersions? versions, String? engineError, bool updating
});




}
/// @nodoc
class _$PrototypeStateCopyWithImpl<$Res>
    implements $PrototypeStateCopyWith<$Res> {
  _$PrototypeStateCopyWithImpl(this._self, this._then);

  final PrototypeState _self;
  final $Res Function(PrototypeState) _then;

/// Create a copy of PrototypeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? quality = null,Object? tasks = null,Object? episodes = null,Object? versions = freezed,Object? engineError = freezed,Object? updating = null,}) {
  return _then(_self.copyWith(
quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as AudioQuality,tasks: null == tasks ? _self.tasks : tasks // ignore: cast_nullable_to_non_nullable
as Map<int, DownloadTask>,episodes: null == episodes ? _self.episodes : episodes // ignore: cast_nullable_to_non_nullable
as List<Episode>,versions: freezed == versions ? _self.versions : versions // ignore: cast_nullable_to_non_nullable
as EngineVersions?,engineError: freezed == engineError ? _self.engineError : engineError // ignore: cast_nullable_to_non_nullable
as String?,updating: null == updating ? _self.updating : updating // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PrototypeState].
extension PrototypeStatePatterns on PrototypeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PrototypeState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PrototypeState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PrototypeState value)  $default,){
final _that = this;
switch (_that) {
case _PrototypeState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PrototypeState value)?  $default,){
final _that = this;
switch (_that) {
case _PrototypeState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AudioQuality quality,  Map<int, DownloadTask> tasks,  List<Episode> episodes,  EngineVersions? versions,  String? engineError,  bool updating)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PrototypeState() when $default != null:
return $default(_that.quality,_that.tasks,_that.episodes,_that.versions,_that.engineError,_that.updating);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AudioQuality quality,  Map<int, DownloadTask> tasks,  List<Episode> episodes,  EngineVersions? versions,  String? engineError,  bool updating)  $default,) {final _that = this;
switch (_that) {
case _PrototypeState():
return $default(_that.quality,_that.tasks,_that.episodes,_that.versions,_that.engineError,_that.updating);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AudioQuality quality,  Map<int, DownloadTask> tasks,  List<Episode> episodes,  EngineVersions? versions,  String? engineError,  bool updating)?  $default,) {final _that = this;
switch (_that) {
case _PrototypeState() when $default != null:
return $default(_that.quality,_that.tasks,_that.episodes,_that.versions,_that.engineError,_that.updating);case _:
  return null;

}
}

}

/// @nodoc


class _PrototypeState implements PrototypeState {
  const _PrototypeState({this.quality = AudioQuality.high, final  Map<int, DownloadTask> tasks = const <int, DownloadTask>{}, final  List<Episode> episodes = const <Episode>[], this.versions, this.engineError, this.updating = false}): _tasks = tasks,_episodes = episodes;
  

@override@JsonKey() final  AudioQuality quality;
 final  Map<int, DownloadTask> _tasks;
@override@JsonKey() Map<int, DownloadTask> get tasks {
  if (_tasks is EqualUnmodifiableMapView) return _tasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_tasks);
}

 final  List<Episode> _episodes;
@override@JsonKey() List<Episode> get episodes {
  if (_episodes is EqualUnmodifiableListView) return _episodes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_episodes);
}

@override final  EngineVersions? versions;
@override final  String? engineError;
@override@JsonKey() final  bool updating;

/// Create a copy of PrototypeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrototypeStateCopyWith<_PrototypeState> get copyWith => __$PrototypeStateCopyWithImpl<_PrototypeState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PrototypeState&&(identical(other.quality, quality) || other.quality == quality)&&const DeepCollectionEquality().equals(other._tasks, _tasks)&&const DeepCollectionEquality().equals(other._episodes, _episodes)&&(identical(other.versions, versions) || other.versions == versions)&&(identical(other.engineError, engineError) || other.engineError == engineError)&&(identical(other.updating, updating) || other.updating == updating));
}


@override
int get hashCode => Object.hash(runtimeType,quality,const DeepCollectionEquality().hash(_tasks),const DeepCollectionEquality().hash(_episodes),versions,engineError,updating);

@override
String toString() {
  return 'PrototypeState(quality: $quality, tasks: $tasks, episodes: $episodes, versions: $versions, engineError: $engineError, updating: $updating)';
}


}

/// @nodoc
abstract mixin class _$PrototypeStateCopyWith<$Res> implements $PrototypeStateCopyWith<$Res> {
  factory _$PrototypeStateCopyWith(_PrototypeState value, $Res Function(_PrototypeState) _then) = __$PrototypeStateCopyWithImpl;
@override @useResult
$Res call({
 AudioQuality quality, Map<int, DownloadTask> tasks, List<Episode> episodes, EngineVersions? versions, String? engineError, bool updating
});




}
/// @nodoc
class __$PrototypeStateCopyWithImpl<$Res>
    implements _$PrototypeStateCopyWith<$Res> {
  __$PrototypeStateCopyWithImpl(this._self, this._then);

  final _PrototypeState _self;
  final $Res Function(_PrototypeState) _then;

/// Create a copy of PrototypeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? quality = null,Object? tasks = null,Object? episodes = null,Object? versions = freezed,Object? engineError = freezed,Object? updating = null,}) {
  return _then(_PrototypeState(
quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as AudioQuality,tasks: null == tasks ? _self._tasks : tasks // ignore: cast_nullable_to_non_nullable
as Map<int, DownloadTask>,episodes: null == episodes ? _self._episodes : episodes // ignore: cast_nullable_to_non_nullable
as List<Episode>,versions: freezed == versions ? _self.versions : versions // ignore: cast_nullable_to_non_nullable
as EngineVersions?,engineError: freezed == engineError ? _self.engineError : engineError // ignore: cast_nullable_to_non_nullable
as String?,updating: null == updating ? _self.updating : updating // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
