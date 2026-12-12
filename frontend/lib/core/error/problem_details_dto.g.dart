// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'problem_details_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FieldErrorDto _$FieldErrorDtoFromJson(Map<String, dynamic> json) =>
    _FieldErrorDto(
      field: json['field'] as String,
      code: json['code'] as String,
      parameters: json['parameters'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$FieldErrorDtoToJson(_FieldErrorDto instance) =>
    <String, dynamic>{
      'field': instance.field,
      'code': instance.code,
      'parameters': instance.parameters,
    };

_ProblemDetailsDto _$ProblemDetailsDtoFromJson(Map<String, dynamic> json) =>
    _ProblemDetailsDto(
      type: json['type'] as String?,
      title: json['title'] as String?,
      status: (json['status'] as num?)?.toInt(),
      instance: json['instance'] as String?,
      code: json['code'] as String?,
      traceId: json['traceId'] as String?,
      params: json['params'] as Map<String, dynamic>?,
      errors: (json['errors'] as List<dynamic>?)
          ?.map((e) => FieldErrorDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ProblemDetailsDtoToJson(_ProblemDetailsDto instance) =>
    <String, dynamic>{
      'type': instance.type,
      'title': instance.title,
      'status': instance.status,
      'instance': instance.instance,
      'code': instance.code,
      'traceId': instance.traceId,
      'params': instance.params,
      'errors': instance.errors,
    };
