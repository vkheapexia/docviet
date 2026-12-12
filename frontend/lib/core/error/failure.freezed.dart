// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Failure {

 String get code;
/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FailureCopyWith<Failure> get copyWith => _$FailureCopyWithImpl<Failure>(this as Failure, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Failure;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Failure&&(identical(other.code, _this.code) || other.code == _this.code));
}


@override
int get hashCode {
  final _this = this as Failure;
  return Object.hash(runtimeType,_this.code);
}

@override
String toString() {
  final _this = this as Failure;
  return 'Failure(code: ${_this.code})';
}


}

/// @nodoc
abstract mixin class $FailureCopyWith<$Res>  {
  factory $FailureCopyWith(Failure value, $Res Function(Failure) _then) = _$FailureCopyWithImpl;
@useResult
$Res call({
 String code
});




}
/// @nodoc
class _$FailureCopyWithImpl<$Res>
    implements $FailureCopyWith<$Res> {
  _$FailureCopyWithImpl(this._self, this._then);

  final Failure _self;
  final $Res Function(Failure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Failure].
extension FailurePatterns on Failure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NetworkFailure value)?  network,TResult Function( TimeoutFailure value)?  timeout,TResult Function( CancelledFailure value)?  cancelled,TResult Function( ValidationFailure value)?  validation,TResult Function( UnauthorizedFailure value)?  unauthorized,TResult Function( ForbiddenFailure value)?  forbidden,TResult Function( NotFoundFailure value)?  notFound,TResult Function( ConflictFailure value)?  conflict,TResult Function( PreconditionFailure value)?  precondition,TResult Function( RateLimitedFailure value)?  rateLimited,TResult Function( ServerFailure value)?  server,TResult Function( UnexpectedFailure value)?  unexpected,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network(_that);case TimeoutFailure() when timeout != null:
return timeout(_that);case CancelledFailure() when cancelled != null:
return cancelled(_that);case ValidationFailure() when validation != null:
return validation(_that);case UnauthorizedFailure() when unauthorized != null:
return unauthorized(_that);case ForbiddenFailure() when forbidden != null:
return forbidden(_that);case NotFoundFailure() when notFound != null:
return notFound(_that);case ConflictFailure() when conflict != null:
return conflict(_that);case PreconditionFailure() when precondition != null:
return precondition(_that);case RateLimitedFailure() when rateLimited != null:
return rateLimited(_that);case ServerFailure() when server != null:
return server(_that);case UnexpectedFailure() when unexpected != null:
return unexpected(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NetworkFailure value)  network,required TResult Function( TimeoutFailure value)  timeout,required TResult Function( CancelledFailure value)  cancelled,required TResult Function( ValidationFailure value)  validation,required TResult Function( UnauthorizedFailure value)  unauthorized,required TResult Function( ForbiddenFailure value)  forbidden,required TResult Function( NotFoundFailure value)  notFound,required TResult Function( ConflictFailure value)  conflict,required TResult Function( PreconditionFailure value)  precondition,required TResult Function( RateLimitedFailure value)  rateLimited,required TResult Function( ServerFailure value)  server,required TResult Function( UnexpectedFailure value)  unexpected,}){
final _that = this;
switch (_that) {
case NetworkFailure():
return network(_that);case TimeoutFailure():
return timeout(_that);case CancelledFailure():
return cancelled(_that);case ValidationFailure():
return validation(_that);case UnauthorizedFailure():
return unauthorized(_that);case ForbiddenFailure():
return forbidden(_that);case NotFoundFailure():
return notFound(_that);case ConflictFailure():
return conflict(_that);case PreconditionFailure():
return precondition(_that);case RateLimitedFailure():
return rateLimited(_that);case ServerFailure():
return server(_that);case UnexpectedFailure():
return unexpected(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NetworkFailure value)?  network,TResult? Function( TimeoutFailure value)?  timeout,TResult? Function( CancelledFailure value)?  cancelled,TResult? Function( ValidationFailure value)?  validation,TResult? Function( UnauthorizedFailure value)?  unauthorized,TResult? Function( ForbiddenFailure value)?  forbidden,TResult? Function( NotFoundFailure value)?  notFound,TResult? Function( ConflictFailure value)?  conflict,TResult? Function( PreconditionFailure value)?  precondition,TResult? Function( RateLimitedFailure value)?  rateLimited,TResult? Function( ServerFailure value)?  server,TResult? Function( UnexpectedFailure value)?  unexpected,}){
final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network(_that);case TimeoutFailure() when timeout != null:
return timeout(_that);case CancelledFailure() when cancelled != null:
return cancelled(_that);case ValidationFailure() when validation != null:
return validation(_that);case UnauthorizedFailure() when unauthorized != null:
return unauthorized(_that);case ForbiddenFailure() when forbidden != null:
return forbidden(_that);case NotFoundFailure() when notFound != null:
return notFound(_that);case ConflictFailure() when conflict != null:
return conflict(_that);case PreconditionFailure() when precondition != null:
return precondition(_that);case RateLimitedFailure() when rateLimited != null:
return rateLimited(_that);case ServerFailure() when server != null:
return server(_that);case UnexpectedFailure() when unexpected != null:
return unexpected(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String code)?  network,TResult Function( String code)?  timeout,TResult Function( String code)?  cancelled,TResult Function( String code,  List<FieldErrorDto> fieldErrors,  String? traceId,  Map<String, Object?>? params)?  validation,TResult Function( String code,  String? traceId,  Map<String, Object?>? params)?  unauthorized,TResult Function( String code,  String? traceId,  Map<String, Object?>? params)?  forbidden,TResult Function( String code,  String? traceId,  Map<String, Object?>? params)?  notFound,TResult Function( String code,  String? traceId,  Map<String, Object?>? params)?  conflict,TResult Function( String code,  String? traceId,  Map<String, Object?>? params)?  precondition,TResult Function( String code,  int? retryAfterSeconds,  String? traceId,  Map<String, Object?>? params)?  rateLimited,TResult Function( String code,  int? statusCode,  String? traceId,  Map<String, Object?>? params)?  server,TResult Function( String code,  String? traceId)?  unexpected,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network(_that.code);case TimeoutFailure() when timeout != null:
return timeout(_that.code);case CancelledFailure() when cancelled != null:
return cancelled(_that.code);case ValidationFailure() when validation != null:
return validation(_that.code,_that.fieldErrors,_that.traceId,_that.params);case UnauthorizedFailure() when unauthorized != null:
return unauthorized(_that.code,_that.traceId,_that.params);case ForbiddenFailure() when forbidden != null:
return forbidden(_that.code,_that.traceId,_that.params);case NotFoundFailure() when notFound != null:
return notFound(_that.code,_that.traceId,_that.params);case ConflictFailure() when conflict != null:
return conflict(_that.code,_that.traceId,_that.params);case PreconditionFailure() when precondition != null:
return precondition(_that.code,_that.traceId,_that.params);case RateLimitedFailure() when rateLimited != null:
return rateLimited(_that.code,_that.retryAfterSeconds,_that.traceId,_that.params);case ServerFailure() when server != null:
return server(_that.code,_that.statusCode,_that.traceId,_that.params);case UnexpectedFailure() when unexpected != null:
return unexpected(_that.code,_that.traceId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String code)  network,required TResult Function( String code)  timeout,required TResult Function( String code)  cancelled,required TResult Function( String code,  List<FieldErrorDto> fieldErrors,  String? traceId,  Map<String, Object?>? params)  validation,required TResult Function( String code,  String? traceId,  Map<String, Object?>? params)  unauthorized,required TResult Function( String code,  String? traceId,  Map<String, Object?>? params)  forbidden,required TResult Function( String code,  String? traceId,  Map<String, Object?>? params)  notFound,required TResult Function( String code,  String? traceId,  Map<String, Object?>? params)  conflict,required TResult Function( String code,  String? traceId,  Map<String, Object?>? params)  precondition,required TResult Function( String code,  int? retryAfterSeconds,  String? traceId,  Map<String, Object?>? params)  rateLimited,required TResult Function( String code,  int? statusCode,  String? traceId,  Map<String, Object?>? params)  server,required TResult Function( String code,  String? traceId)  unexpected,}) {final _that = this;
switch (_that) {
case NetworkFailure():
return network(_that.code);case TimeoutFailure():
return timeout(_that.code);case CancelledFailure():
return cancelled(_that.code);case ValidationFailure():
return validation(_that.code,_that.fieldErrors,_that.traceId,_that.params);case UnauthorizedFailure():
return unauthorized(_that.code,_that.traceId,_that.params);case ForbiddenFailure():
return forbidden(_that.code,_that.traceId,_that.params);case NotFoundFailure():
return notFound(_that.code,_that.traceId,_that.params);case ConflictFailure():
return conflict(_that.code,_that.traceId,_that.params);case PreconditionFailure():
return precondition(_that.code,_that.traceId,_that.params);case RateLimitedFailure():
return rateLimited(_that.code,_that.retryAfterSeconds,_that.traceId,_that.params);case ServerFailure():
return server(_that.code,_that.statusCode,_that.traceId,_that.params);case UnexpectedFailure():
return unexpected(_that.code,_that.traceId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String code)?  network,TResult? Function( String code)?  timeout,TResult? Function( String code)?  cancelled,TResult? Function( String code,  List<FieldErrorDto> fieldErrors,  String? traceId,  Map<String, Object?>? params)?  validation,TResult? Function( String code,  String? traceId,  Map<String, Object?>? params)?  unauthorized,TResult? Function( String code,  String? traceId,  Map<String, Object?>? params)?  forbidden,TResult? Function( String code,  String? traceId,  Map<String, Object?>? params)?  notFound,TResult? Function( String code,  String? traceId,  Map<String, Object?>? params)?  conflict,TResult? Function( String code,  String? traceId,  Map<String, Object?>? params)?  precondition,TResult? Function( String code,  int? retryAfterSeconds,  String? traceId,  Map<String, Object?>? params)?  rateLimited,TResult? Function( String code,  int? statusCode,  String? traceId,  Map<String, Object?>? params)?  server,TResult? Function( String code,  String? traceId)?  unexpected,}) {final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network(_that.code);case TimeoutFailure() when timeout != null:
return timeout(_that.code);case CancelledFailure() when cancelled != null:
return cancelled(_that.code);case ValidationFailure() when validation != null:
return validation(_that.code,_that.fieldErrors,_that.traceId,_that.params);case UnauthorizedFailure() when unauthorized != null:
return unauthorized(_that.code,_that.traceId,_that.params);case ForbiddenFailure() when forbidden != null:
return forbidden(_that.code,_that.traceId,_that.params);case NotFoundFailure() when notFound != null:
return notFound(_that.code,_that.traceId,_that.params);case ConflictFailure() when conflict != null:
return conflict(_that.code,_that.traceId,_that.params);case PreconditionFailure() when precondition != null:
return precondition(_that.code,_that.traceId,_that.params);case RateLimitedFailure() when rateLimited != null:
return rateLimited(_that.code,_that.retryAfterSeconds,_that.traceId,_that.params);case ServerFailure() when server != null:
return server(_that.code,_that.statusCode,_that.traceId,_that.params);case UnexpectedFailure() when unexpected != null:
return unexpected(_that.code,_that.traceId);case _:
  return null;

}
}

}

/// @nodoc


class NetworkFailure extends Failure {
  const NetworkFailure({this.code = ErrorCodes.networkUnavailable}): super._();
  

@override@JsonKey() final  String code;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NetworkFailureCopyWith<NetworkFailure> get copyWith => _$NetworkFailureCopyWithImpl<NetworkFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NetworkFailure&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code);
}

@override
String toString() {
    return 'Failure.network(code: $code)';
}


}

/// @nodoc
abstract mixin class $NetworkFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $NetworkFailureCopyWith(NetworkFailure value, $Res Function(NetworkFailure) _then) = _$NetworkFailureCopyWithImpl;
@override @useResult
$Res call({
 String code
});




}
/// @nodoc
class _$NetworkFailureCopyWithImpl<$Res>
    implements $NetworkFailureCopyWith<$Res> {
  _$NetworkFailureCopyWithImpl(this._self, this._then);

  final NetworkFailure _self;
  final $Res Function(NetworkFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,}) {
  return _then(NetworkFailure(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class TimeoutFailure extends Failure {
  const TimeoutFailure({this.code = ErrorCodes.requestTimeout}): super._();
  

@override@JsonKey() final  String code;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimeoutFailureCopyWith<TimeoutFailure> get copyWith => _$TimeoutFailureCopyWithImpl<TimeoutFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TimeoutFailure&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code);
}

@override
String toString() {
    return 'Failure.timeout(code: $code)';
}


}

/// @nodoc
abstract mixin class $TimeoutFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $TimeoutFailureCopyWith(TimeoutFailure value, $Res Function(TimeoutFailure) _then) = _$TimeoutFailureCopyWithImpl;
@override @useResult
$Res call({
 String code
});




}
/// @nodoc
class _$TimeoutFailureCopyWithImpl<$Res>
    implements $TimeoutFailureCopyWith<$Res> {
  _$TimeoutFailureCopyWithImpl(this._self, this._then);

  final TimeoutFailure _self;
  final $Res Function(TimeoutFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,}) {
  return _then(TimeoutFailure(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CancelledFailure extends Failure {
  const CancelledFailure({this.code = ErrorCodes.requestCancelled}): super._();
  

@override@JsonKey() final  String code;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CancelledFailureCopyWith<CancelledFailure> get copyWith => _$CancelledFailureCopyWithImpl<CancelledFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelledFailure&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code);
}

@override
String toString() {
    return 'Failure.cancelled(code: $code)';
}


}

/// @nodoc
abstract mixin class $CancelledFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $CancelledFailureCopyWith(CancelledFailure value, $Res Function(CancelledFailure) _then) = _$CancelledFailureCopyWithImpl;
@override @useResult
$Res call({
 String code
});




}
/// @nodoc
class _$CancelledFailureCopyWithImpl<$Res>
    implements $CancelledFailureCopyWith<$Res> {
  _$CancelledFailureCopyWithImpl(this._self, this._then);

  final CancelledFailure _self;
  final $Res Function(CancelledFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,}) {
  return _then(CancelledFailure(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ValidationFailure extends Failure {
  const ValidationFailure({this.code = ErrorCodes.validationFailed,  List<FieldErrorDto> fieldErrors = const <FieldErrorDto>[], this.traceId,  Map<String, Object?>? params}): _fieldErrors = fieldErrors,_params = params,super._();
  

@override@JsonKey() final  String code;
 final  List<FieldErrorDto> _fieldErrors;
@JsonKey() List<FieldErrorDto> get fieldErrors {
  if (_fieldErrors is EqualUnmodifiableListView) return _fieldErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fieldErrors);
}

 final  String? traceId;
 final  Map<String, Object?>? _params;
 Map<String, Object?>? get params {
  final value = _params;
  if (value == null) return null;
  if (_params is EqualUnmodifiableMapView) return _params;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ValidationFailureCopyWith<ValidationFailure> get copyWith => _$ValidationFailureCopyWithImpl<ValidationFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ValidationFailure&&(identical(other.code, code) || other.code == code)&&const DeepCollectionEquality().equals(other.fieldErrors, _fieldErrors)&&(identical(other.traceId, traceId) || other.traceId == traceId)&&const DeepCollectionEquality().equals(other.params, _params));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,const DeepCollectionEquality().hash(_fieldErrors),traceId,const DeepCollectionEquality().hash(_params));
}

@override
String toString() {
    return 'Failure.validation(code: $code, fieldErrors: $fieldErrors, traceId: $traceId, params: $params)';
}


}

/// @nodoc
abstract mixin class $ValidationFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $ValidationFailureCopyWith(ValidationFailure value, $Res Function(ValidationFailure) _then) = _$ValidationFailureCopyWithImpl;
@override @useResult
$Res call({
 String code, List<FieldErrorDto> fieldErrors, String? traceId, Map<String, Object?>? params
});




}
/// @nodoc
class _$ValidationFailureCopyWithImpl<$Res>
    implements $ValidationFailureCopyWith<$Res> {
  _$ValidationFailureCopyWithImpl(this._self, this._then);

  final ValidationFailure _self;
  final $Res Function(ValidationFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? fieldErrors = null,Object? traceId = freezed,Object? params = freezed,}) {
  return _then(ValidationFailure(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,fieldErrors: null == fieldErrors ? _self._fieldErrors : fieldErrors // ignore: cast_nullable_to_non_nullable
as List<FieldErrorDto>,traceId: freezed == traceId ? _self.traceId : traceId // ignore: cast_nullable_to_non_nullable
as String?,params: freezed == params ? _self._params : params // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,
  ));
}


}

/// @nodoc


class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({this.code = ErrorCodes.authRequired, this.traceId,  Map<String, Object?>? params}): _params = params,super._();
  

@override@JsonKey() final  String code;
 final  String? traceId;
 final  Map<String, Object?>? _params;
 Map<String, Object?>? get params {
  final value = _params;
  if (value == null) return null;
  if (_params is EqualUnmodifiableMapView) return _params;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnauthorizedFailureCopyWith<UnauthorizedFailure> get copyWith => _$UnauthorizedFailureCopyWithImpl<UnauthorizedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnauthorizedFailure&&(identical(other.code, code) || other.code == code)&&(identical(other.traceId, traceId) || other.traceId == traceId)&&const DeepCollectionEquality().equals(other.params, _params));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,traceId,const DeepCollectionEquality().hash(_params));
}

@override
String toString() {
    return 'Failure.unauthorized(code: $code, traceId: $traceId, params: $params)';
}


}

/// @nodoc
abstract mixin class $UnauthorizedFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $UnauthorizedFailureCopyWith(UnauthorizedFailure value, $Res Function(UnauthorizedFailure) _then) = _$UnauthorizedFailureCopyWithImpl;
@override @useResult
$Res call({
 String code, String? traceId, Map<String, Object?>? params
});




}
/// @nodoc
class _$UnauthorizedFailureCopyWithImpl<$Res>
    implements $UnauthorizedFailureCopyWith<$Res> {
  _$UnauthorizedFailureCopyWithImpl(this._self, this._then);

  final UnauthorizedFailure _self;
  final $Res Function(UnauthorizedFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? traceId = freezed,Object? params = freezed,}) {
  return _then(UnauthorizedFailure(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,traceId: freezed == traceId ? _self.traceId : traceId // ignore: cast_nullable_to_non_nullable
as String?,params: freezed == params ? _self._params : params // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,
  ));
}


}

/// @nodoc


class ForbiddenFailure extends Failure {
  const ForbiddenFailure({this.code = ErrorCodes.forbidden, this.traceId,  Map<String, Object?>? params}): _params = params,super._();
  

@override@JsonKey() final  String code;
 final  String? traceId;
 final  Map<String, Object?>? _params;
 Map<String, Object?>? get params {
  final value = _params;
  if (value == null) return null;
  if (_params is EqualUnmodifiableMapView) return _params;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ForbiddenFailureCopyWith<ForbiddenFailure> get copyWith => _$ForbiddenFailureCopyWithImpl<ForbiddenFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ForbiddenFailure&&(identical(other.code, code) || other.code == code)&&(identical(other.traceId, traceId) || other.traceId == traceId)&&const DeepCollectionEquality().equals(other.params, _params));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,traceId,const DeepCollectionEquality().hash(_params));
}

@override
String toString() {
    return 'Failure.forbidden(code: $code, traceId: $traceId, params: $params)';
}


}

/// @nodoc
abstract mixin class $ForbiddenFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $ForbiddenFailureCopyWith(ForbiddenFailure value, $Res Function(ForbiddenFailure) _then) = _$ForbiddenFailureCopyWithImpl;
@override @useResult
$Res call({
 String code, String? traceId, Map<String, Object?>? params
});




}
/// @nodoc
class _$ForbiddenFailureCopyWithImpl<$Res>
    implements $ForbiddenFailureCopyWith<$Res> {
  _$ForbiddenFailureCopyWithImpl(this._self, this._then);

  final ForbiddenFailure _self;
  final $Res Function(ForbiddenFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? traceId = freezed,Object? params = freezed,}) {
  return _then(ForbiddenFailure(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,traceId: freezed == traceId ? _self.traceId : traceId // ignore: cast_nullable_to_non_nullable
as String?,params: freezed == params ? _self._params : params // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,
  ));
}


}

/// @nodoc


class NotFoundFailure extends Failure {
  const NotFoundFailure({this.code = ErrorCodes.resourceNotFound, this.traceId,  Map<String, Object?>? params}): _params = params,super._();
  

@override@JsonKey() final  String code;
 final  String? traceId;
 final  Map<String, Object?>? _params;
 Map<String, Object?>? get params {
  final value = _params;
  if (value == null) return null;
  if (_params is EqualUnmodifiableMapView) return _params;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotFoundFailureCopyWith<NotFoundFailure> get copyWith => _$NotFoundFailureCopyWithImpl<NotFoundFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotFoundFailure&&(identical(other.code, code) || other.code == code)&&(identical(other.traceId, traceId) || other.traceId == traceId)&&const DeepCollectionEquality().equals(other.params, _params));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,traceId,const DeepCollectionEquality().hash(_params));
}

@override
String toString() {
    return 'Failure.notFound(code: $code, traceId: $traceId, params: $params)';
}


}

/// @nodoc
abstract mixin class $NotFoundFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $NotFoundFailureCopyWith(NotFoundFailure value, $Res Function(NotFoundFailure) _then) = _$NotFoundFailureCopyWithImpl;
@override @useResult
$Res call({
 String code, String? traceId, Map<String, Object?>? params
});




}
/// @nodoc
class _$NotFoundFailureCopyWithImpl<$Res>
    implements $NotFoundFailureCopyWith<$Res> {
  _$NotFoundFailureCopyWithImpl(this._self, this._then);

  final NotFoundFailure _self;
  final $Res Function(NotFoundFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? traceId = freezed,Object? params = freezed,}) {
  return _then(NotFoundFailure(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,traceId: freezed == traceId ? _self.traceId : traceId // ignore: cast_nullable_to_non_nullable
as String?,params: freezed == params ? _self._params : params // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,
  ));
}


}

/// @nodoc


class ConflictFailure extends Failure {
  const ConflictFailure({this.code = ErrorCodes.conflict, this.traceId,  Map<String, Object?>? params}): _params = params,super._();
  

@override@JsonKey() final  String code;
 final  String? traceId;
 final  Map<String, Object?>? _params;
 Map<String, Object?>? get params {
  final value = _params;
  if (value == null) return null;
  if (_params is EqualUnmodifiableMapView) return _params;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConflictFailureCopyWith<ConflictFailure> get copyWith => _$ConflictFailureCopyWithImpl<ConflictFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConflictFailure&&(identical(other.code, code) || other.code == code)&&(identical(other.traceId, traceId) || other.traceId == traceId)&&const DeepCollectionEquality().equals(other.params, _params));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,traceId,const DeepCollectionEquality().hash(_params));
}

@override
String toString() {
    return 'Failure.conflict(code: $code, traceId: $traceId, params: $params)';
}


}

/// @nodoc
abstract mixin class $ConflictFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $ConflictFailureCopyWith(ConflictFailure value, $Res Function(ConflictFailure) _then) = _$ConflictFailureCopyWithImpl;
@override @useResult
$Res call({
 String code, String? traceId, Map<String, Object?>? params
});




}
/// @nodoc
class _$ConflictFailureCopyWithImpl<$Res>
    implements $ConflictFailureCopyWith<$Res> {
  _$ConflictFailureCopyWithImpl(this._self, this._then);

  final ConflictFailure _self;
  final $Res Function(ConflictFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? traceId = freezed,Object? params = freezed,}) {
  return _then(ConflictFailure(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,traceId: freezed == traceId ? _self.traceId : traceId // ignore: cast_nullable_to_non_nullable
as String?,params: freezed == params ? _self._params : params // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,
  ));
}


}

/// @nodoc


class PreconditionFailure extends Failure {
  const PreconditionFailure({this.code = ErrorCodes.staleVersion, this.traceId,  Map<String, Object?>? params}): _params = params,super._();
  

@override@JsonKey() final  String code;
 final  String? traceId;
 final  Map<String, Object?>? _params;
 Map<String, Object?>? get params {
  final value = _params;
  if (value == null) return null;
  if (_params is EqualUnmodifiableMapView) return _params;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PreconditionFailureCopyWith<PreconditionFailure> get copyWith => _$PreconditionFailureCopyWithImpl<PreconditionFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PreconditionFailure&&(identical(other.code, code) || other.code == code)&&(identical(other.traceId, traceId) || other.traceId == traceId)&&const DeepCollectionEquality().equals(other.params, _params));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,traceId,const DeepCollectionEquality().hash(_params));
}

@override
String toString() {
    return 'Failure.precondition(code: $code, traceId: $traceId, params: $params)';
}


}

/// @nodoc
abstract mixin class $PreconditionFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $PreconditionFailureCopyWith(PreconditionFailure value, $Res Function(PreconditionFailure) _then) = _$PreconditionFailureCopyWithImpl;
@override @useResult
$Res call({
 String code, String? traceId, Map<String, Object?>? params
});




}
/// @nodoc
class _$PreconditionFailureCopyWithImpl<$Res>
    implements $PreconditionFailureCopyWith<$Res> {
  _$PreconditionFailureCopyWithImpl(this._self, this._then);

  final PreconditionFailure _self;
  final $Res Function(PreconditionFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? traceId = freezed,Object? params = freezed,}) {
  return _then(PreconditionFailure(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,traceId: freezed == traceId ? _self.traceId : traceId // ignore: cast_nullable_to_non_nullable
as String?,params: freezed == params ? _self._params : params // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,
  ));
}


}

/// @nodoc


class RateLimitedFailure extends Failure {
  const RateLimitedFailure({this.code = ErrorCodes.rateLimited, this.retryAfterSeconds, this.traceId,  Map<String, Object?>? params}): _params = params,super._();
  

@override@JsonKey() final  String code;
 final  int? retryAfterSeconds;
 final  String? traceId;
 final  Map<String, Object?>? _params;
 Map<String, Object?>? get params {
  final value = _params;
  if (value == null) return null;
  if (_params is EqualUnmodifiableMapView) return _params;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RateLimitedFailureCopyWith<RateLimitedFailure> get copyWith => _$RateLimitedFailureCopyWithImpl<RateLimitedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RateLimitedFailure&&(identical(other.code, code) || other.code == code)&&(identical(other.retryAfterSeconds, retryAfterSeconds) || other.retryAfterSeconds == retryAfterSeconds)&&(identical(other.traceId, traceId) || other.traceId == traceId)&&const DeepCollectionEquality().equals(other.params, _params));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,retryAfterSeconds,traceId,const DeepCollectionEquality().hash(_params));
}

@override
String toString() {
    return 'Failure.rateLimited(code: $code, retryAfterSeconds: $retryAfterSeconds, traceId: $traceId, params: $params)';
}


}

/// @nodoc
abstract mixin class $RateLimitedFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $RateLimitedFailureCopyWith(RateLimitedFailure value, $Res Function(RateLimitedFailure) _then) = _$RateLimitedFailureCopyWithImpl;
@override @useResult
$Res call({
 String code, int? retryAfterSeconds, String? traceId, Map<String, Object?>? params
});




}
/// @nodoc
class _$RateLimitedFailureCopyWithImpl<$Res>
    implements $RateLimitedFailureCopyWith<$Res> {
  _$RateLimitedFailureCopyWithImpl(this._self, this._then);

  final RateLimitedFailure _self;
  final $Res Function(RateLimitedFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? retryAfterSeconds = freezed,Object? traceId = freezed,Object? params = freezed,}) {
  return _then(RateLimitedFailure(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,retryAfterSeconds: freezed == retryAfterSeconds ? _self.retryAfterSeconds : retryAfterSeconds // ignore: cast_nullable_to_non_nullable
as int?,traceId: freezed == traceId ? _self.traceId : traceId // ignore: cast_nullable_to_non_nullable
as String?,params: freezed == params ? _self._params : params // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,
  ));
}


}

/// @nodoc


class ServerFailure extends Failure {
  const ServerFailure({this.code = ErrorCodes.internalError, this.statusCode, this.traceId,  Map<String, Object?>? params}): _params = params,super._();
  

@override@JsonKey() final  String code;
 final  int? statusCode;
 final  String? traceId;
 final  Map<String, Object?>? _params;
 Map<String, Object?>? get params {
  final value = _params;
  if (value == null) return null;
  if (_params is EqualUnmodifiableMapView) return _params;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServerFailureCopyWith<ServerFailure> get copyWith => _$ServerFailureCopyWithImpl<ServerFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServerFailure&&(identical(other.code, code) || other.code == code)&&(identical(other.statusCode, statusCode) || other.statusCode == statusCode)&&(identical(other.traceId, traceId) || other.traceId == traceId)&&const DeepCollectionEquality().equals(other.params, _params));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,statusCode,traceId,const DeepCollectionEquality().hash(_params));
}

@override
String toString() {
    return 'Failure.server(code: $code, statusCode: $statusCode, traceId: $traceId, params: $params)';
}


}

/// @nodoc
abstract mixin class $ServerFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $ServerFailureCopyWith(ServerFailure value, $Res Function(ServerFailure) _then) = _$ServerFailureCopyWithImpl;
@override @useResult
$Res call({
 String code, int? statusCode, String? traceId, Map<String, Object?>? params
});




}
/// @nodoc
class _$ServerFailureCopyWithImpl<$Res>
    implements $ServerFailureCopyWith<$Res> {
  _$ServerFailureCopyWithImpl(this._self, this._then);

  final ServerFailure _self;
  final $Res Function(ServerFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? statusCode = freezed,Object? traceId = freezed,Object? params = freezed,}) {
  return _then(ServerFailure(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,statusCode: freezed == statusCode ? _self.statusCode : statusCode // ignore: cast_nullable_to_non_nullable
as int?,traceId: freezed == traceId ? _self.traceId : traceId // ignore: cast_nullable_to_non_nullable
as String?,params: freezed == params ? _self._params : params // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,
  ));
}


}

/// @nodoc


class UnexpectedFailure extends Failure {
  const UnexpectedFailure({this.code = ErrorCodes.unexpectedError, this.traceId}): super._();
  

@override@JsonKey() final  String code;
 final  String? traceId;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnexpectedFailureCopyWith<UnexpectedFailure> get copyWith => _$UnexpectedFailureCopyWithImpl<UnexpectedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnexpectedFailure&&(identical(other.code, code) || other.code == code)&&(identical(other.traceId, traceId) || other.traceId == traceId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,traceId);
}

@override
String toString() {
    return 'Failure.unexpected(code: $code, traceId: $traceId)';
}


}

/// @nodoc
abstract mixin class $UnexpectedFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $UnexpectedFailureCopyWith(UnexpectedFailure value, $Res Function(UnexpectedFailure) _then) = _$UnexpectedFailureCopyWithImpl;
@override @useResult
$Res call({
 String code, String? traceId
});




}
/// @nodoc
class _$UnexpectedFailureCopyWithImpl<$Res>
    implements $UnexpectedFailureCopyWith<$Res> {
  _$UnexpectedFailureCopyWithImpl(this._self, this._then);

  final UnexpectedFailure _self;
  final $Res Function(UnexpectedFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? traceId = freezed,}) {
  return _then(UnexpectedFailure(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,traceId: freezed == traceId ? _self.traceId : traceId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
