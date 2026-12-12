import 'package:freezed_annotation/freezed_annotation.dart';

part 'problem_details_dto.freezed.dart';
part 'problem_details_dto.g.dart';

/// Field-level validation entry mirroring `DocViet.SharedKernel.FieldError`.
@freezed
abstract class FieldErrorDto with _$FieldErrorDto {
  const factory FieldErrorDto({
    required String field,
    required String code,
    Map<String, Object?>? parameters,
  }) = _FieldErrorDto;

  factory FieldErrorDto.fromJson(Map<String, Object?> json) =>
      _$FieldErrorDtoFromJson(json);
}

/// RFC 9457 Problem Details contract returned by `DocViet.Api`.
@freezed
abstract class ProblemDetailsDto with _$ProblemDetailsDto {
  const factory ProblemDetailsDto({
    String? type,
    String? title,
    int? status,
    String? instance,
    String? code,
    String? traceId,
    Map<String, Object?>? params,
    List<FieldErrorDto>? errors,
  }) = _ProblemDetailsDto;

  factory ProblemDetailsDto.fromJson(Map<String, Object?> json) =>
      _$ProblemDetailsDtoFromJson(json);
}
