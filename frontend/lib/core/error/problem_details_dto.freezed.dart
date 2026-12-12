// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'problem_details_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FieldErrorDto {

 String get field; String get code; Map<String, Object?>? get parameters;
/// Create a copy of FieldErrorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FieldErrorDtoCopyWith<FieldErrorDto> get copyWith => _$FieldErrorDtoCopyWithImpl<FieldErrorDto>(this as FieldErrorDto, _$identity);

  /// Serializes this FieldErrorDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FieldErrorDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FieldErrorDto&&(identical(other.field, _this.field) || other.field == _this.field)&&(identical(other.code, _this.code) || other.code == _this.code)&&const DeepCollectionEquality().equals(other.parameters, _this.parameters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FieldErrorDto;
  return Object.hash(runtimeType,_this.field,_this.code,const DeepCollectionEquality().hash(_this.parameters));
}

@override
String toString() {
  final _this = this as FieldErrorDto;
  return 'FieldErrorDto(field: ${_this.field}, code: ${_this.code}, parameters: ${_this.parameters})';
}


}

/// @nodoc
abstract mixin class $FieldErrorDtoCopyWith<$Res>  {
  factory $FieldErrorDtoCopyWith(FieldErrorDto value, $Res Function(FieldErrorDto) _then) = _$FieldErrorDtoCopyWithImpl;
@useResult
$Res call({
 String field, String code, Map<String, Object?>? parameters
});




}
/// @nodoc
class _$FieldErrorDtoCopyWithImpl<$Res>
    implements $FieldErrorDtoCopyWith<$Res> {
  _$FieldErrorDtoCopyWithImpl(this._self, this._then);

  final FieldErrorDto _self;
  final $Res Function(FieldErrorDto) _then;

/// Create a copy of FieldErrorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? field = null,Object? code = null,Object? parameters = freezed,}) {
  return _then(FieldErrorDto(
field: null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,parameters: freezed == parameters ? _self.parameters : parameters // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,
  ));
}

}


/// Adds pattern-matching-related methods to [FieldErrorDto].
extension FieldErrorDtoPatterns on FieldErrorDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FieldErrorDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FieldErrorDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FieldErrorDto value)  $default,){
final _that = this;
switch (_that) {
case _FieldErrorDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FieldErrorDto value)?  $default,){
final _that = this;
switch (_that) {
case _FieldErrorDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String field,  String code,  Map<String, Object?>? parameters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FieldErrorDto() when $default != null:
return $default(_that.field,_that.code,_that.parameters);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String field,  String code,  Map<String, Object?>? parameters)  $default,) {final _that = this;
switch (_that) {
case _FieldErrorDto():
return $default(_that.field,_that.code,_that.parameters);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String field,  String code,  Map<String, Object?>? parameters)?  $default,) {final _that = this;
switch (_that) {
case _FieldErrorDto() when $default != null:
return $default(_that.field,_that.code,_that.parameters);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FieldErrorDto implements FieldErrorDto {
  const _FieldErrorDto({required this.field, required this.code,  Map<String, Object?>? parameters}): _parameters = parameters;
  factory _FieldErrorDto.fromJson(Map<String, dynamic> json) => _$FieldErrorDtoFromJson(json);

@override final  String field;
@override final  String code;
 final  Map<String, Object?>? _parameters;
@override Map<String, Object?>? get parameters {
  final value = _parameters;
  if (value == null) return null;
  if (_parameters is EqualUnmodifiableMapView) return _parameters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of FieldErrorDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FieldErrorDtoCopyWith<_FieldErrorDto> get copyWith => __$FieldErrorDtoCopyWithImpl<_FieldErrorDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FieldErrorDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FieldErrorDto&&(identical(other.field, field) || other.field == field)&&(identical(other.code, code) || other.code == code)&&const DeepCollectionEquality().equals(other.parameters, _parameters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,field,code,const DeepCollectionEquality().hash(_parameters));
}

@override
String toString() {
    return 'FieldErrorDto(field: $field, code: $code, parameters: $parameters)';
}


}

/// @nodoc
abstract mixin class _$FieldErrorDtoCopyWith<$Res> implements $FieldErrorDtoCopyWith<$Res> {
  factory _$FieldErrorDtoCopyWith(_FieldErrorDto value, $Res Function(_FieldErrorDto) _then) = __$FieldErrorDtoCopyWithImpl;
@override @useResult
$Res call({
 String field, String code, Map<String, Object?>? parameters
});




}
/// @nodoc
class __$FieldErrorDtoCopyWithImpl<$Res>
    implements _$FieldErrorDtoCopyWith<$Res> {
  __$FieldErrorDtoCopyWithImpl(this._self, this._then);

  final _FieldErrorDto _self;
  final $Res Function(_FieldErrorDto) _then;

/// Create a copy of FieldErrorDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? field = null,Object? code = null,Object? parameters = freezed,}) {
  return _then(_FieldErrorDto(
field: null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,parameters: freezed == parameters ? _self._parameters : parameters // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,
  ));
}


}


/// @nodoc
mixin _$ProblemDetailsDto {

 String? get type; String? get title; int? get status; String? get instance; String? get code; String? get traceId; Map<String, Object?>? get params; List<FieldErrorDto>? get errors;
/// Create a copy of ProblemDetailsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProblemDetailsDtoCopyWith<ProblemDetailsDto> get copyWith => _$ProblemDetailsDtoCopyWithImpl<ProblemDetailsDto>(this as ProblemDetailsDto, _$identity);

  /// Serializes this ProblemDetailsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProblemDetailsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProblemDetailsDto&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.instance, _this.instance) || other.instance == _this.instance)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.traceId, _this.traceId) || other.traceId == _this.traceId)&&const DeepCollectionEquality().equals(other.params, _this.params)&&const DeepCollectionEquality().equals(other.errors, _this.errors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProblemDetailsDto;
  return Object.hash(runtimeType,_this.type,_this.title,_this.status,_this.instance,_this.code,_this.traceId,const DeepCollectionEquality().hash(_this.params),const DeepCollectionEquality().hash(_this.errors));
}

@override
String toString() {
  final _this = this as ProblemDetailsDto;
  return 'ProblemDetailsDto(type: ${_this.type}, title: ${_this.title}, status: ${_this.status}, instance: ${_this.instance}, code: ${_this.code}, traceId: ${_this.traceId}, params: ${_this.params}, errors: ${_this.errors})';
}


}

/// @nodoc
abstract mixin class $ProblemDetailsDtoCopyWith<$Res>  {
  factory $ProblemDetailsDtoCopyWith(ProblemDetailsDto value, $Res Function(ProblemDetailsDto) _then) = _$ProblemDetailsDtoCopyWithImpl;
@useResult
$Res call({
 String? type, String? title, int? status, String? instance, String? code, String? traceId, Map<String, Object?>? params, List<FieldErrorDto>? errors
});




}
/// @nodoc
class _$ProblemDetailsDtoCopyWithImpl<$Res>
    implements $ProblemDetailsDtoCopyWith<$Res> {
  _$ProblemDetailsDtoCopyWithImpl(this._self, this._then);

  final ProblemDetailsDto _self;
  final $Res Function(ProblemDetailsDto) _then;

/// Create a copy of ProblemDetailsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = freezed,Object? title = freezed,Object? status = freezed,Object? instance = freezed,Object? code = freezed,Object? traceId = freezed,Object? params = freezed,Object? errors = freezed,}) {
  return _then(ProblemDetailsDto(
type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as int?,instance: freezed == instance ? _self.instance : instance // ignore: cast_nullable_to_non_nullable
as String?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,traceId: freezed == traceId ? _self.traceId : traceId // ignore: cast_nullable_to_non_nullable
as String?,params: freezed == params ? _self.params : params // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,errors: freezed == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as List<FieldErrorDto>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProblemDetailsDto].
extension ProblemDetailsDtoPatterns on ProblemDetailsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProblemDetailsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProblemDetailsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProblemDetailsDto value)  $default,){
final _that = this;
switch (_that) {
case _ProblemDetailsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProblemDetailsDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProblemDetailsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? type,  String? title,  int? status,  String? instance,  String? code,  String? traceId,  Map<String, Object?>? params,  List<FieldErrorDto>? errors)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProblemDetailsDto() when $default != null:
return $default(_that.type,_that.title,_that.status,_that.instance,_that.code,_that.traceId,_that.params,_that.errors);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? type,  String? title,  int? status,  String? instance,  String? code,  String? traceId,  Map<String, Object?>? params,  List<FieldErrorDto>? errors)  $default,) {final _that = this;
switch (_that) {
case _ProblemDetailsDto():
return $default(_that.type,_that.title,_that.status,_that.instance,_that.code,_that.traceId,_that.params,_that.errors);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? type,  String? title,  int? status,  String? instance,  String? code,  String? traceId,  Map<String, Object?>? params,  List<FieldErrorDto>? errors)?  $default,) {final _that = this;
switch (_that) {
case _ProblemDetailsDto() when $default != null:
return $default(_that.type,_that.title,_that.status,_that.instance,_that.code,_that.traceId,_that.params,_that.errors);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProblemDetailsDto implements ProblemDetailsDto {
  const _ProblemDetailsDto({this.type, this.title, this.status, this.instance, this.code, this.traceId,  Map<String, Object?>? params,  List<FieldErrorDto>? errors}): _params = params,_errors = errors;
  factory _ProblemDetailsDto.fromJson(Map<String, dynamic> json) => _$ProblemDetailsDtoFromJson(json);

@override final  String? type;
@override final  String? title;
@override final  int? status;
@override final  String? instance;
@override final  String? code;
@override final  String? traceId;
 final  Map<String, Object?>? _params;
@override Map<String, Object?>? get params {
  final value = _params;
  if (value == null) return null;
  if (_params is EqualUnmodifiableMapView) return _params;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  List<FieldErrorDto>? _errors;
@override List<FieldErrorDto>? get errors {
  final value = _errors;
  if (value == null) return null;
  if (_errors is EqualUnmodifiableListView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ProblemDetailsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProblemDetailsDtoCopyWith<_ProblemDetailsDto> get copyWith => __$ProblemDetailsDtoCopyWithImpl<_ProblemDetailsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProblemDetailsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProblemDetailsDto&&(identical(other.type, type) || other.type == type)&&(identical(other.title, title) || other.title == title)&&(identical(other.status, status) || other.status == status)&&(identical(other.instance, instance) || other.instance == instance)&&(identical(other.code, code) || other.code == code)&&(identical(other.traceId, traceId) || other.traceId == traceId)&&const DeepCollectionEquality().equals(other.params, _params)&&const DeepCollectionEquality().equals(other.errors, _errors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,title,status,instance,code,traceId,const DeepCollectionEquality().hash(_params),const DeepCollectionEquality().hash(_errors));
}

@override
String toString() {
    return 'ProblemDetailsDto(type: $type, title: $title, status: $status, instance: $instance, code: $code, traceId: $traceId, params: $params, errors: $errors)';
}


}

/// @nodoc
abstract mixin class _$ProblemDetailsDtoCopyWith<$Res> implements $ProblemDetailsDtoCopyWith<$Res> {
  factory _$ProblemDetailsDtoCopyWith(_ProblemDetailsDto value, $Res Function(_ProblemDetailsDto) _then) = __$ProblemDetailsDtoCopyWithImpl;
@override @useResult
$Res call({
 String? type, String? title, int? status, String? instance, String? code, String? traceId, Map<String, Object?>? params, List<FieldErrorDto>? errors
});




}
/// @nodoc
class __$ProblemDetailsDtoCopyWithImpl<$Res>
    implements _$ProblemDetailsDtoCopyWith<$Res> {
  __$ProblemDetailsDtoCopyWithImpl(this._self, this._then);

  final _ProblemDetailsDto _self;
  final $Res Function(_ProblemDetailsDto) _then;

/// Create a copy of ProblemDetailsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = freezed,Object? title = freezed,Object? status = freezed,Object? instance = freezed,Object? code = freezed,Object? traceId = freezed,Object? params = freezed,Object? errors = freezed,}) {
  return _then(_ProblemDetailsDto(
type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as int?,instance: freezed == instance ? _self.instance : instance // ignore: cast_nullable_to_non_nullable
as String?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,traceId: freezed == traceId ? _self.traceId : traceId // ignore: cast_nullable_to_non_nullable
as String?,params: freezed == params ? _self._params : params // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,errors: freezed == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as List<FieldErrorDto>?,
  ));
}


}

// dart format on
