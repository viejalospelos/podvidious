// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'popular_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PopularState {

 List<Video> get videos; bool get loading; Failure? get failure;
/// Create a copy of PopularState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PopularStateCopyWith<PopularState> get copyWith => _$PopularStateCopyWithImpl<PopularState>(this as PopularState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PopularState&&const DeepCollectionEquality().equals(other.videos, videos)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(videos),loading,failure);

@override
String toString() {
  return 'PopularState(videos: $videos, loading: $loading, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $PopularStateCopyWith<$Res>  {
  factory $PopularStateCopyWith(PopularState value, $Res Function(PopularState) _then) = _$PopularStateCopyWithImpl;
@useResult
$Res call({
 List<Video> videos, bool loading, Failure? failure
});




}
/// @nodoc
class _$PopularStateCopyWithImpl<$Res>
    implements $PopularStateCopyWith<$Res> {
  _$PopularStateCopyWithImpl(this._self, this._then);

  final PopularState _self;
  final $Res Function(PopularState) _then;

/// Create a copy of PopularState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? videos = null,Object? loading = null,Object? failure = freezed,}) {
  return _then(_self.copyWith(
videos: null == videos ? _self.videos : videos // ignore: cast_nullable_to_non_nullable
as List<Video>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [PopularState].
extension PopularStatePatterns on PopularState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PopularState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PopularState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PopularState value)  $default,){
final _that = this;
switch (_that) {
case _PopularState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PopularState value)?  $default,){
final _that = this;
switch (_that) {
case _PopularState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Video> videos,  bool loading,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PopularState() when $default != null:
return $default(_that.videos,_that.loading,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Video> videos,  bool loading,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _PopularState():
return $default(_that.videos,_that.loading,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Video> videos,  bool loading,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _PopularState() when $default != null:
return $default(_that.videos,_that.loading,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _PopularState implements PopularState {
  const _PopularState({final  List<Video> videos = const <Video>[], this.loading = true, this.failure}): _videos = videos;
  

 final  List<Video> _videos;
@override@JsonKey() List<Video> get videos {
  if (_videos is EqualUnmodifiableListView) return _videos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_videos);
}

@override@JsonKey() final  bool loading;
@override final  Failure? failure;

/// Create a copy of PopularState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PopularStateCopyWith<_PopularState> get copyWith => __$PopularStateCopyWithImpl<_PopularState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PopularState&&const DeepCollectionEquality().equals(other._videos, _videos)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_videos),loading,failure);

@override
String toString() {
  return 'PopularState(videos: $videos, loading: $loading, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$PopularStateCopyWith<$Res> implements $PopularStateCopyWith<$Res> {
  factory _$PopularStateCopyWith(_PopularState value, $Res Function(_PopularState) _then) = __$PopularStateCopyWithImpl;
@override @useResult
$Res call({
 List<Video> videos, bool loading, Failure? failure
});




}
/// @nodoc
class __$PopularStateCopyWithImpl<$Res>
    implements _$PopularStateCopyWith<$Res> {
  __$PopularStateCopyWithImpl(this._self, this._then);

  final _PopularState _self;
  final $Res Function(_PopularState) _then;

/// Create a copy of PopularState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? videos = null,Object? loading = null,Object? failure = freezed,}) {
  return _then(_PopularState(
videos: null == videos ? _self._videos : videos // ignore: cast_nullable_to_non_nullable
as List<Video>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
