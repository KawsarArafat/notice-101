// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticeListState {

 List<Notice> get notices; NoticeFilter get filter; String? get expandedNoticeId; bool get isRefreshing; bool get hasLoadError; String? get savingNoticeId; bool get isMarkAllReadPending; FailedNoticeOperation? get failedOperation;
/// Create a copy of NoticeListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeListStateCopyWith<NoticeListState> get copyWith => _$NoticeListStateCopyWithImpl<NoticeListState>(this as NoticeListState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeListState&&const DeepCollectionEquality().equals(other.notices, notices)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.expandedNoticeId, expandedNoticeId) || other.expandedNoticeId == expandedNoticeId)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.hasLoadError, hasLoadError) || other.hasLoadError == hasLoadError)&&(identical(other.savingNoticeId, savingNoticeId) || other.savingNoticeId == savingNoticeId)&&(identical(other.isMarkAllReadPending, isMarkAllReadPending) || other.isMarkAllReadPending == isMarkAllReadPending)&&(identical(other.failedOperation, failedOperation) || other.failedOperation == failedOperation));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(notices),filter,expandedNoticeId,isRefreshing,hasLoadError,savingNoticeId,isMarkAllReadPending,failedOperation);

@override
String toString() {
  return 'NoticeListState(notices: $notices, filter: $filter, expandedNoticeId: $expandedNoticeId, isRefreshing: $isRefreshing, hasLoadError: $hasLoadError, savingNoticeId: $savingNoticeId, isMarkAllReadPending: $isMarkAllReadPending, failedOperation: $failedOperation)';
}


}

/// @nodoc
abstract mixin class $NoticeListStateCopyWith<$Res>  {
  factory $NoticeListStateCopyWith(NoticeListState value, $Res Function(NoticeListState) _then) = _$NoticeListStateCopyWithImpl;
@useResult
$Res call({
 List<Notice> notices, NoticeFilter filter, String? expandedNoticeId, bool isRefreshing, bool hasLoadError, String? savingNoticeId, bool isMarkAllReadPending, FailedNoticeOperation? failedOperation
});




}
/// @nodoc
class _$NoticeListStateCopyWithImpl<$Res>
    implements $NoticeListStateCopyWith<$Res> {
  _$NoticeListStateCopyWithImpl(this._self, this._then);

  final NoticeListState _self;
  final $Res Function(NoticeListState) _then;

/// Create a copy of NoticeListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? notices = null,Object? filter = null,Object? expandedNoticeId = freezed,Object? isRefreshing = null,Object? hasLoadError = null,Object? savingNoticeId = freezed,Object? isMarkAllReadPending = null,Object? failedOperation = freezed,}) {
  return _then(_self.copyWith(
notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,expandedNoticeId: freezed == expandedNoticeId ? _self.expandedNoticeId : expandedNoticeId // ignore: cast_nullable_to_non_nullable
as String?,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,hasLoadError: null == hasLoadError ? _self.hasLoadError : hasLoadError // ignore: cast_nullable_to_non_nullable
as bool,savingNoticeId: freezed == savingNoticeId ? _self.savingNoticeId : savingNoticeId // ignore: cast_nullable_to_non_nullable
as String?,isMarkAllReadPending: null == isMarkAllReadPending ? _self.isMarkAllReadPending : isMarkAllReadPending // ignore: cast_nullable_to_non_nullable
as bool,failedOperation: freezed == failedOperation ? _self.failedOperation : failedOperation // ignore: cast_nullable_to_non_nullable
as FailedNoticeOperation?,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticeListState].
extension NoticeListStatePatterns on NoticeListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticeListState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticeListState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticeListState value)  $default,){
final _that = this;
switch (_that) {
case _NoticeListState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticeListState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticeListState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Notice> notices,  NoticeFilter filter,  String? expandedNoticeId,  bool isRefreshing,  bool hasLoadError,  String? savingNoticeId,  bool isMarkAllReadPending,  FailedNoticeOperation? failedOperation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticeListState() when $default != null:
return $default(_that.notices,_that.filter,_that.expandedNoticeId,_that.isRefreshing,_that.hasLoadError,_that.savingNoticeId,_that.isMarkAllReadPending,_that.failedOperation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Notice> notices,  NoticeFilter filter,  String? expandedNoticeId,  bool isRefreshing,  bool hasLoadError,  String? savingNoticeId,  bool isMarkAllReadPending,  FailedNoticeOperation? failedOperation)  $default,) {final _that = this;
switch (_that) {
case _NoticeListState():
return $default(_that.notices,_that.filter,_that.expandedNoticeId,_that.isRefreshing,_that.hasLoadError,_that.savingNoticeId,_that.isMarkAllReadPending,_that.failedOperation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Notice> notices,  NoticeFilter filter,  String? expandedNoticeId,  bool isRefreshing,  bool hasLoadError,  String? savingNoticeId,  bool isMarkAllReadPending,  FailedNoticeOperation? failedOperation)?  $default,) {final _that = this;
switch (_that) {
case _NoticeListState() when $default != null:
return $default(_that.notices,_that.filter,_that.expandedNoticeId,_that.isRefreshing,_that.hasLoadError,_that.savingNoticeId,_that.isMarkAllReadPending,_that.failedOperation);case _:
  return null;

}
}

}

/// @nodoc


class _NoticeListState extends NoticeListState {
  const _NoticeListState({final  List<Notice> notices = const [], this.filter = NoticeFilter.all, this.expandedNoticeId, this.isRefreshing = false, this.hasLoadError = false, this.savingNoticeId, this.isMarkAllReadPending = false, this.failedOperation}): _notices = notices,super._();
  

 final  List<Notice> _notices;
@override@JsonKey() List<Notice> get notices {
  if (_notices is EqualUnmodifiableListView) return _notices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notices);
}

@override@JsonKey() final  NoticeFilter filter;
@override final  String? expandedNoticeId;
@override@JsonKey() final  bool isRefreshing;
@override@JsonKey() final  bool hasLoadError;
@override final  String? savingNoticeId;
@override@JsonKey() final  bool isMarkAllReadPending;
@override final  FailedNoticeOperation? failedOperation;

/// Create a copy of NoticeListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticeListStateCopyWith<_NoticeListState> get copyWith => __$NoticeListStateCopyWithImpl<_NoticeListState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticeListState&&const DeepCollectionEquality().equals(other._notices, _notices)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.expandedNoticeId, expandedNoticeId) || other.expandedNoticeId == expandedNoticeId)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.hasLoadError, hasLoadError) || other.hasLoadError == hasLoadError)&&(identical(other.savingNoticeId, savingNoticeId) || other.savingNoticeId == savingNoticeId)&&(identical(other.isMarkAllReadPending, isMarkAllReadPending) || other.isMarkAllReadPending == isMarkAllReadPending)&&(identical(other.failedOperation, failedOperation) || other.failedOperation == failedOperation));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_notices),filter,expandedNoticeId,isRefreshing,hasLoadError,savingNoticeId,isMarkAllReadPending,failedOperation);

@override
String toString() {
  return 'NoticeListState(notices: $notices, filter: $filter, expandedNoticeId: $expandedNoticeId, isRefreshing: $isRefreshing, hasLoadError: $hasLoadError, savingNoticeId: $savingNoticeId, isMarkAllReadPending: $isMarkAllReadPending, failedOperation: $failedOperation)';
}


}

/// @nodoc
abstract mixin class _$NoticeListStateCopyWith<$Res> implements $NoticeListStateCopyWith<$Res> {
  factory _$NoticeListStateCopyWith(_NoticeListState value, $Res Function(_NoticeListState) _then) = __$NoticeListStateCopyWithImpl;
@override @useResult
$Res call({
 List<Notice> notices, NoticeFilter filter, String? expandedNoticeId, bool isRefreshing, bool hasLoadError, String? savingNoticeId, bool isMarkAllReadPending, FailedNoticeOperation? failedOperation
});




}
/// @nodoc
class __$NoticeListStateCopyWithImpl<$Res>
    implements _$NoticeListStateCopyWith<$Res> {
  __$NoticeListStateCopyWithImpl(this._self, this._then);

  final _NoticeListState _self;
  final $Res Function(_NoticeListState) _then;

/// Create a copy of NoticeListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? notices = null,Object? filter = null,Object? expandedNoticeId = freezed,Object? isRefreshing = null,Object? hasLoadError = null,Object? savingNoticeId = freezed,Object? isMarkAllReadPending = null,Object? failedOperation = freezed,}) {
  return _then(_NoticeListState(
notices: null == notices ? _self._notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,expandedNoticeId: freezed == expandedNoticeId ? _self.expandedNoticeId : expandedNoticeId // ignore: cast_nullable_to_non_nullable
as String?,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,hasLoadError: null == hasLoadError ? _self.hasLoadError : hasLoadError // ignore: cast_nullable_to_non_nullable
as bool,savingNoticeId: freezed == savingNoticeId ? _self.savingNoticeId : savingNoticeId // ignore: cast_nullable_to_non_nullable
as String?,isMarkAllReadPending: null == isMarkAllReadPending ? _self.isMarkAllReadPending : isMarkAllReadPending // ignore: cast_nullable_to_non_nullable
as bool,failedOperation: freezed == failedOperation ? _self.failedOperation : failedOperation // ignore: cast_nullable_to_non_nullable
as FailedNoticeOperation?,
  ));
}


}

// dart format on
